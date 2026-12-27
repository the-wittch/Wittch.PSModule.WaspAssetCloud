function Invoke-WaspSingleLookup {
    # These endpoints return an empty model when nothing matches.
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Endpoint,
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Key,
        [string[]]$KeyName,
        [Parameter(Mandatory)][scriptblock]$BodyBuilder,

        [Parameter(Mandatory)][string]$KeyField,

        [Parameter(Mandatory)][System.Collections.IDictionary]$Parameter,
        [string]$TypeName
    )

    if ($Key.Count -eq 0) { return }
    $context = Get-WaspContext
    $throw = [bool]$Parameter['ThrowOnError']

    for ($i = 0; $i -lt $Key.Count; $i++) {
        $body = & $BodyBuilder $Key[$i]
        $response = Invoke-WaspApi -Endpoint $Endpoint -Method POST -Body $body -ReadOnly -Context $context -ThrowOnError:$throw
        if ($null -eq $response) { return }
        if ($Parameter['Raw']) {
            $response
            continue
        }
        $data = $response.Data
        $value = $data
        foreach ($part in $KeyField.Split('.')) { if ($null -ne $value) { $value = $value.$part } }
        if (-not [string]::IsNullOrWhiteSpace([string]$value)) {
            Add-WaspTypeName -InputObject $data -TypeName $TypeName
        }
        elseif ($response.HasError -ne $true) {
            $name = if ($KeyName) { $KeyName[$i] } else { [string]$Key[$i] }
            $record = New-WaspErrorRecord -ErrorId 'WaspNotFound' -Category ObjectNotFound -Operation "POST $Endpoint" -Message "'$name' was not found." -Item $name
            if ($throw) { $PSCmdlet.ThrowTerminatingError($record) }
            Write-Error -ErrorRecord $record
        }
    }
}
