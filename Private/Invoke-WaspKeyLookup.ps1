function Invoke-WaspKeyLookup {
    # Several endpoints return every record when the key list is empty.
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Endpoint,

        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Key,

        [string[]]$KeyName,

        [Parameter(Mandatory)][System.Collections.IDictionary]$Parameter,

        [scriptblock]$BodyBuilder,

        [string]$TypeName,

        [int[]]$NoMatchCode = @()
    )

    if ($Key.Count -eq 0) { return }
    if (-not $KeyName) { $KeyName = @($Key | ForEach-Object { [string]$_ }) }
    $context = Get-WaspContext
    $throw = [bool]$Parameter['ThrowOnError']
    $operation = "POST $Endpoint"

    for ($start = 0; $start -lt $Key.Count; $start += $context.BatchSize) {
        $end = [math]::Min($start + $context.BatchSize, $Key.Count) - 1
        $chunk = @($Key[$start..$end])
        $names = @($KeyName[$start..$end])
        $body = if ($BodyBuilder) { & $BodyBuilder $chunk } else { , $chunk }

        $response = Invoke-WaspApi -Endpoint $Endpoint -Method POST -Body $body -ReadOnly -Context $context -SkipEnvelopeError -ThrowOnError:$throw
        if ($null -eq $response) { return }

        $failures = @(Get-WaspEnvelopeError -Envelope $response)
        $entryFailures = @(foreach ($entry in @($response.Data)) { if ($entry -and $entry.PSObject.Properties['HasError'] -and $entry.HasError) { $entry } })
        if ($failures.Count -gt 0 -and $entryFailures.Count -eq 0) {
            if (@($failures | Where-Object { $_.ResultCode -notin $NoMatchCode }).Count -eq 0) {
                Write-Verbose "${operation}: no matching records."
            }
            else {
                $record = New-WaspResultError -Message $failures -Operation $operation -ApiKey $context.ApiKey
                if ($throw) { $PSCmdlet.ThrowTerminatingError($record) }
                Write-Error -ErrorRecord $record
            }
        }
        if ($Parameter['Raw']) {
            $response
            continue
        }
        Expand-WaspResultList -Response $response -Operation $operation -Key $names -TypeName $TypeName -ThrowOnError:$throw
    }
}
