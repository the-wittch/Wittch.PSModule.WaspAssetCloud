function Get-WaspApiKey {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [uri]$BaseUri,

        [AllowNull()]
        [object]$Setting
    )

    $tenant = $BaseUri.Authority.ToLowerInvariant()

    if (-not [string]::IsNullOrWhiteSpace($env:WASP_API_KEY)) {
        return [pscustomobject]@{ ApiKey = (ConvertTo-WaspSecureKey -ApiKey $env:WASP_API_KEY); Source = 'Environment' }
    }

    if ($Setting -and $Setting.SecretVault -and $Setting.SecretName) {
        if ($Setting.SecretTenant -ne $tenant) {
            throw "The configured vault secret belongs to '$($Setting.SecretTenant)', not '$tenant'. Save a key for this tenant with Set-WaspConfig -ApiKey -SecretVault."
        }
        Assert-WaspSecretManagement -SecretVault $Setting.SecretVault
        try {
            $secret = Get-Secret -Vault $Setting.SecretVault -Name $Setting.SecretName -ErrorAction Stop
        }
        catch {
            throw "The API key could not be read from secret vault '$($Setting.SecretVault)'. Unlock the vault, or save the key again with Set-WaspConfig -ApiKey -SecretVault."
        }
        return [pscustomobject]@{ ApiKey = (ConvertTo-WaspSecureKey -ApiKey $secret); Source = 'SecretVault' }
    }

    $stored = Get-WaspStoredKeyInfo
    if (-not $stored) {
        throw "No API key is available for '$tenant'. Use Connect-WaspAssetCloud, Set-WaspConfig -ApiKey, or the WASP_API_KEY environment variable."
    }

    if ($stored.Format -eq 'Current') {
        if ($stored.Tenant -ne $tenant) {
            throw "The saved API key belongs to '$($stored.Tenant)', not '$tenant', so it was not used. Save a key for this tenant with Set-WaspConfig -ApiKey."
        }
        return [pscustomobject]@{ ApiKey = (Unprotect-WaspStoredKey -Protected $stored.ProtectedKey); Source = 'EncryptedFile' }
    }

    # 1.0 key files do not record their tenant.
    if (-not (Test-WaspWindowsPlatform)) {
        throw "The key file '$($stored.Path)' was written by version 1 in plaintext and is not used any more. Move it to a vault with Set-WaspConfig -MigrateApiKey -SecretVault <vault>, or delete it with Remove-WaspConfig -ApiKey."
    }
    if (-not $Setting -or -not $Setting.BaseUrl -or $Setting.SchemaVersion -ge 2) {
        throw 'The API key saved by version 1 is not linked to a tenant. Run Set-WaspConfig -MigrateApiKey to link it to the configured tenant, or save it again with Set-WaspConfig -ApiKey.'
    }
    $savedUri = Resolve-WaspBaseUri -BaseUrl $Setting.BaseUrl -AllowCustomHost:([bool]$Setting.AllowCustomHost)
    if ($savedUri.Authority.ToLowerInvariant() -ne $tenant) {
        throw "The saved API key belongs to '$($savedUri.Authority)', not '$tenant', so it was not used."
    }
    Write-Warning 'Using an API key saved by version 1 of this module. Run Set-WaspConfig -MigrateApiKey to upgrade it.'
    return [pscustomobject]@{ ApiKey = (Unprotect-WaspStoredKey -Protected ([System.IO.File]::ReadAllText($stored.Path))); Source = 'LegacyEncryptedFile' }
}
