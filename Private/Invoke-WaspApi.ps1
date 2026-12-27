function Invoke-WaspApi {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Endpoint,

        [ValidateSet('GET', 'POST', 'PUT', 'PATCH', 'DELETE')]
        [string]$Method = 'POST',

        [AllowNull()]
        [AllowEmptyCollection()]
        [object]$Body,

        [switch]$ReadOnly,

        [object]$Context,

        [ValidateRange(0, 86400)]
        [int]$TimeoutSec = 0,

        [string]$OutFile,

        [int[]]$NoMatchCode = @(),

        [switch]$SkipEnvelopeError,

        [switch]$ThrowOnError
    )

    if (-not $Context) {
        $Context = Get-WaspContext
    }
    if ($Context.BaseUri.Scheme -ne 'https') {
        throw 'AssetCloud requests require HTTPS.'
    }
    $uri = New-WaspRequestUri -BaseUri $Context.BaseUri -Endpoint $Endpoint
    if ($TimeoutSec -eq 0) { $TimeoutSec = $Context.TimeoutSec }

    $json = $null
    if ($PSBoundParameters.ContainsKey('Body') -and $null -ne $Body) {
        $json = ConvertTo-WaspJson -InputObject $Body
    }

    $operation = "$Method $Endpoint"
    $mutation = -not $ReadOnly
    $clock = [System.Diagnostics.Stopwatch]::StartNew()
    $attempt = 0
    $response = $null
    $record = $null

    while ($true) {
        $attempt++
        $record = $null
        $response = $null
        Write-Verbose "$operation (attempt $attempt)"
        try {
            $response = Send-WaspHttpRequest -Uri $uri -Method $Method -ApiKey $Context.ApiKey -JsonBody $json -TimeoutSec $TimeoutSec -OutFile $OutFile
        }
        catch {
            $record = Resolve-WaspApiError -Exception $_.Exception -Operation $operation -Mutation:$mutation -ApiKey $Context.ApiKey
        }
        if ($response -and ($response.StatusCode -lt 200 -or $response.StatusCode -ge 300)) {
            $record = Resolve-WaspApiError -Response $response -Operation $operation -Mutation:$mutation -ApiKey $Context.ApiKey
        }
        if (-not $record) { break }

        # A 429 was never processed, so writes can be repeated too.
        $retryable = if ($response) {
            $response.StatusCode -eq 429 -or ($ReadOnly -and $response.StatusCode -in @(408, 502, 503, 504))
        }
        else {
            $ReadOnly -and $record.TargetObject.ErrorId -in @('WaspTimeout', 'WaspDnsFailure', 'WaspConnectionFailure', 'WaspConnectionInterrupted')
        }
        if (-not $retryable -or $attempt -gt $Context.MaximumRetryCount) { break }

        $delay = Get-WaspRetryDelay -Attempt $attempt -BaseDelaySec $Context.RetryDelaySec -Header $(if ($response) { $response.Headers })
        if ($delay -gt $script:WaspMaximumRetryDelaySec -or ($clock.Elapsed.TotalSeconds + $delay) -gt $script:WaspMaximumRequestDurationSec) {
            Write-Verbose "Not retrying: the required wait of $([math]::Round($delay, 1)) seconds exceeds the limit."
            break
        }
        Write-Verbose "Retrying in $([math]::Round($delay, 1)) seconds."
        Wait-WaspDelay -Seconds $delay
    }

    if (-not $record) {
        $result = if ($OutFile) {
            Read-WaspFileResponse -Path $OutFile -Header $response.Headers
        }
        else {
            ConvertFrom-WaspResponse -Response $response -Operation $operation -Mutation:$mutation
        }
        if ($result -is [System.Management.Automation.ErrorRecord]) {
            $record = $result
        }
        else {
            $failures = @(Get-WaspEnvelopeError -Envelope $result)
            if ($failures.Count -eq 0 -or $SkipEnvelopeError) {
                return $result
            }
            if (@($failures | Where-Object { $_.ResultCode -notin $NoMatchCode }).Count -eq 0) {
                Write-Verbose "${operation}: no matching records."
                return $result
            }
            $record = New-WaspResultError -Message $failures -Operation $operation -ApiKey $Context.ApiKey -CorrelationId (Get-WaspCorrelationId -Header $response.Headers)
            if (-not $ThrowOnError) {
                Write-Error -ErrorRecord $record
                return $result
            }
        }
    }

    if ($ThrowOnError) {
        $PSCmdlet.ThrowTerminatingError($record)
    }
    Write-Error -ErrorRecord $record
}
