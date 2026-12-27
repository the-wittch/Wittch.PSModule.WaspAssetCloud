function Invoke-WaspBatch {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Endpoint,
        [Parameter(Mandatory)][object]$Batch,

        [Parameter(Mandatory)][System.Collections.IDictionary]$Parameter,

        [ValidateSet('Array', 'SaveRequest', 'Dictionary')]
        [string]$Shape = 'Array',

        [scriptblock]$BodyBuilder,

        [switch]$Atomic,

        [switch]$Uncorrelated
    )

    if ($Batch.Records.Count -eq 0) { return }
    $context = Get-WaspContext
    $batchSize = if ($Parameter.ContainsKey('BatchSize')) { [int]$Parameter['BatchSize'] } else { $context.BatchSize }
    $throw = [bool]$Parameter['ThrowOnError']
    $operation = "POST $Endpoint"

    $groups = if ($Shape -eq 'SaveRequest') {
        @($Batch.Records | Group-Object -Property { @($_.ApplicableField | Sort-Object) -join '|' })
    }
    else {
        @([pscustomobject]@{ Group = $Batch.Records.ToArray() })
    }
    $chunks = New-Object System.Collections.Generic.List[object]
    foreach ($group in $groups) {
        $members = @($group.Group)
        for ($start = 0; $start -lt $members.Count; $start += $batchSize) {
            $chunks.Add(@($members[$start..([math]::Min($start + $batchSize, $members.Count) - 1)]))
        }
    }
    if ($Atomic -and $chunks.Count -gt 1) {
        Write-Warning "The $($Batch.Records.Count) records are sent as $($chunks.Count) requests. The all-or-nothing check applies to each request, not to the whole set."
    }

    $sent = 0
    foreach ($chunk in $chunks) {
        $chunk = @($chunk)
        $body = if ($BodyBuilder) {
            & $BodyBuilder $chunk
        }
        elseif ($Shape -eq 'SaveRequest') {
            $request = [ordered]@{}
            if ($chunk[0].ApplicableField) { $request['ApplicableFields'] = @($chunk[0].ApplicableField) }
            $request['Data'] = @($chunk | ForEach-Object { $_.Body })
            $request
        }
        elseif ($Shape -eq 'Dictionary') {
            $request = [ordered]@{}
            foreach ($record in $chunk) { $request[$record.Name] = @($record.Body) }
            $request
        }
        else {
            , @($chunk | ForEach-Object { $_.Body })
        }

        $response = Invoke-WaspApi -Endpoint $Endpoint -Method POST -Body $body -Context $context -SkipEnvelopeError -ThrowOnError:$throw
        if ($null -eq $response) {
            $unsent = $Batch.Records.Count - $sent - $chunk.Count
            if ($unsent -gt 0) { Write-Warning "$unsent more records were not sent because of the error." }
            return
        }
        $sent += $chunk.Count
        if ($Parameter['Raw']) { $response }
        Write-WaspBatchResult -Response $response -Record $chunk -Operation $operation -Quiet:([bool]$Parameter['Raw']) -Uncorrelated:$Uncorrelated -ThrowOnError:$throw -ApiKey $context.ApiKey
    }
}

function Write-WaspBatchResult {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Response,
        [Parameter(Mandatory)][object[]]$Record,
        [Parameter(Mandatory)][string]$Operation,
        [switch]$Quiet,
        [switch]$Uncorrelated,
        [switch]$ThrowOnError,
        [System.Security.SecureString]$ApiKey
    )

    # ResultList, a bare list of messages, or a list of envelopes, depending on the endpoint.
    $lines = New-Object System.Collections.Generic.List[object]
    $transactionId = @()
    $data = $Response.Data
    if ($null -ne $data) {
        if ($data -is [System.Management.Automation.PSCustomObject] -and $data.PSObject.Properties['ResultList']) {
            foreach ($line in @($data.ResultList)) { $lines.Add($line) }
        }
        elseif (@($data)[0] -is [ValueType]) {
            $transactionId = @($data)
        }
        else {
            foreach ($entry in @($data)) {
                if ($null -eq $entry) { continue }
                if ($entry.PSObject.Properties['HasError']) {
                    $failure = @(Get-WaspEnvelopeError -Envelope $entry)[0]
                    if ($failure) { $lines.Add($failure) }
                    else {
                        $note = @($entry.Messages | Where-Object { $_ })[0]
                        $lines.Add($(if ($note) { $note } else { [pscustomobject]@{ ResultCode = 0; Message = ''; FieldName = $null; HttpStatusCode = 200 } }))
                    }
                }
                elseif ($entry.PSObject.Properties['ResultCode']) {
                    $lines.Add($entry)
                }
            }
        }
    }

    $correlated = -not $Uncorrelated -and $lines.Count -eq $Record.Count
    $errors = New-Object System.Collections.Generic.List[object]
    $results = New-Object System.Collections.Generic.List[object]

    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        $failed = Test-WaspFailureMessage -Message $line
        $name = if ($correlated) { $Record[$i].Name } elseif ($line.FieldName) { [string]$line.FieldName } else { $null }
        $results.Add([pscustomobject]@{
                PSTypeName    = 'Wasp.OperationResult'
                Operation     = $Operation
                Name          = $name
                Success       = -not $failed
                ResultCode    = $line.ResultCode
                Message       = Protect-WaspSensitiveText -Text ([string]$line.Message) -ApiKey $ApiKey
                TransactionId = @()
                BatchNumber   = $Response.BatchNumber
            })
        if ($failed) {
            $item = if ($correlated) { $Record[$i].Body } else { $null }
            $errors.Add((New-WaspResultError -Message @($line) -Operation $Operation -ApiKey $ApiKey -Item $item -ItemName $name))
        }
    }

    $envelope = @(Get-WaspEnvelopeError -Envelope $Response)
    $reportedFailures = 0
    if ($null -ne $data -and $data -is [System.Management.Automation.PSCustomObject]) { $reportedFailures = [int]$data.ErrorCount }
    if ($errors.Count -eq 0 -and ($envelope.Count -gt 0 -or $reportedFailures -gt 0)) {
        if ($envelope.Count -eq 0) {
            $envelope = @([pscustomobject]@{ ResultCode = -1; Message = "The server reported $reportedFailures failed records without details."; FieldName = $null; HttpStatusCode = $null })
        }
        $errors.Add((New-WaspResultError -Message $envelope -Operation $Operation -ApiKey $ApiKey -Item @($Record.Name)))
        $results.Clear()
    }
    if ($results.Count -eq 0) {
        $text = @($Response.Messages | Where-Object { $_.Message } | ForEach-Object { $_.Message }) -join ' '
        $results.Add([pscustomobject]@{
                PSTypeName    = 'Wasp.OperationResult'
                Operation     = $Operation
                Name          = @($Record.Name) -join ', '
                Success       = $errors.Count -eq 0
                ResultCode    = @($Response.Messages | Where-Object { $_ } | ForEach-Object { $_.ResultCode })[0]
                Message       = Protect-WaspSensitiveText -Text $text -ApiKey $ApiKey
                TransactionId = $transactionId
                BatchNumber   = $Response.BatchNumber
            })
    }

    if (-not $Quiet) { $results }
    foreach ($entry in $errors) {
        if ($ThrowOnError) { $PSCmdlet.ThrowTerminatingError($entry) }
        Write-Error -ErrorRecord $entry
    }
}
