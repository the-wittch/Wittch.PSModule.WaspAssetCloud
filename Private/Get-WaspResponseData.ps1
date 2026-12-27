function Get-WaspResponseData {
    [CmdletBinding()]
    param(
        [AllowNull()]
        [object]$Response
    )

    if ($null -eq $Response -or -not $Response.PSObject.Properties['Data']) {
        return
    }
    foreach ($item in @($Response.Data)) {
        if ($null -ne $item) { $item }
    }
}
