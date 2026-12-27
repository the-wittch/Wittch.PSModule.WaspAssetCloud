function Invoke-WaspTextSearch {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Endpoint,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Body,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Parameter,
        [string]$TypeName,
        [object]$Context,
        [int[]]$NoMatchCode = @(),

        [int]$Cap = 500
    )

    $response = Invoke-WaspApi -Endpoint $Endpoint -Method POST -Body $Body -ReadOnly -Context $Context -NoMatchCode $NoMatchCode -ThrowOnError:([bool]$Parameter['ThrowOnError'])
    if ($null -eq $response) { return }
    $rows = @(Get-WaspResponseData -Response $response)
    if ($Cap -gt 0 -and $rows.Count -ge $Cap) {
        Write-Warning "The search returned $($rows.Count) records, the most this endpoint provides, so matches may be missing. Narrow the search or use the matching Get- command with -Filter and -All."
    }
    if ($Parameter['Raw']) { return $response }
    foreach ($row in $rows) { Add-WaspTypeName -InputObject $row -TypeName $TypeName }
}
