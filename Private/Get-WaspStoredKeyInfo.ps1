function Get-WaspStoredKeyInfo {
    # 1.0 stored the raw key text, in plaintext outside Windows.
    [CmdletBinding()]
    param()

    $root = Get-WaspDataPath
    $current = Join-Path $root 'credential.json'
    if (Test-Path -LiteralPath $current) {
        try {
            $content = [System.IO.File]::ReadAllText($current) | ConvertFrom-Json -ErrorAction Stop
        }
        catch {
            $content = $null
        }
        if (-not $content -or -not $content.Tenant -or -not $content.ProtectedKey) {
            throw "The credential file '$current' is corrupted. Run Set-WaspConfig -ApiKey again to replace it."
        }
        return [pscustomobject]@{ Format = 'Current'; Path = $current; Tenant = [string]$content.Tenant; ProtectedKey = [string]$content.ProtectedKey }
    }

    $legacy = Join-Path $root 'ApiKey.secure'
    if (Test-Path -LiteralPath $legacy) {
        return [pscustomobject]@{ Format = 'Legacy'; Path = $legacy; Tenant = $null; ProtectedKey = $null }
    }
    return $null
}
