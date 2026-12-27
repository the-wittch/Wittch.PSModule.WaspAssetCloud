function Write-WaspConfig {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [System.Collections.IDictionary]$Setting
    )

    $merged = [ordered]@{ SchemaVersion = 2 }
    $existing = Read-WaspConfig
    foreach ($name in $script:WaspSettingNames) {
        $value = if ($Setting.Contains($name)) { $Setting[$name] } elseif ($existing) { $existing.$name } else { $null }
        if ($null -ne $value) {
            $merged[$name] = $value
        }
    }
    foreach ($name in $Setting.Keys) {
        if ($name -notin $script:WaspSettingNames) {
            throw "Unknown setting '$name'."
        }
    }

    $path = Join-Path (Get-WaspDataPath -Create) 'settings.json'
    Write-WaspFileAtomic -Path $path -Content (ConvertTo-Json -InputObject ([pscustomobject]$merged))
}
