function Read-WaspConfig {
    [CmdletBinding()]
    param()

    $path = Join-Path (Get-WaspDataPath) 'settings.json'
    if (-not (Test-Path -LiteralPath $path)) {
        return $null
    }

    try {
        $raw = [System.IO.File]::ReadAllText($path) | ConvertFrom-Json -ErrorAction Stop
    }
    catch {
        throw "The configuration file '$path' is corrupted and could not be read. Run Remove-WaspConfig, then Set-WaspConfig again."
    }
    if ($null -eq $raw -or $raw -isnot [System.Management.Automation.PSCustomObject]) {
        throw "The configuration file '$path' is corrupted and could not be read. Run Remove-WaspConfig, then Set-WaspConfig again."
    }

    $settings = [ordered]@{ SchemaVersion = $(if ($raw.PSObject.Properties["SchemaVersion"]) { $raw.SchemaVersion } else { 1 }) }
    foreach ($name in $script:WaspSettingNames) {
        $property = $raw.PSObject.Properties[$name]
        $settings[$name] = if ($property) { $property.Value } else { $null }
    }
    return [pscustomobject]$settings
}
