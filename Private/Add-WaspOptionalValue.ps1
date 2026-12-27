function Add-WaspOptionalValue {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Parameter,

        [Parameter(Mandatory)][System.Collections.IDictionary]$Map
    )

    foreach ($field in $Map.Keys) {
        $name = $Map[$field]
        if (-not $Parameter.ContainsKey($name)) { continue }
        $value = $Parameter[$name]
        if ($null -eq $value -or ($value -is [string] -and [string]::IsNullOrWhiteSpace($value))) { continue }
        $Record[$field] = $value
    }
}
