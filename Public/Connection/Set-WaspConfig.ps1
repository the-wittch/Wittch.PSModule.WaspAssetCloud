function Set-WaspConfig {
    <#
    .SYNOPSIS
        Saves AssetCloud connection settings for the current user.
    .DESCRIPTION
        Only the settings you supply are changed. The API key is saved in a SecretManagement vault
        when -SecretVault is used or already configured, otherwise in a file encrypted with Windows
        DPAPI. On Linux and macOS a vault is required, because there is no equivalent encryption;
        the key is never written as plain text.

        A saved key is linked to its tenant and is never used for another one.
    .PARAMETER BaseUrl
        Tenant root, such as https://contoso.waspassetcloud.com. HTTPS is required.
    .PARAMETER ApiKey
        API key as a SecureString. A plain string is still accepted for compatibility with version 1,
        with a warning, because it can end up in the command history.
    .PARAMETER AllowCustomHost
        Trust a -BaseUrl outside waspassetcloud.com. Use only for your own on-premise AssetCloud server.
    .PARAMETER SecretVault
        Name of a registered Microsoft.PowerShell.SecretManagement vault. Without -ApiKey, an existing
        secret in that vault is used.
    .PARAMETER SecretName
        Name of the secret. Defaults to WaspAssetCloud-<tenant host>.
    .PARAMETER MigrateApiKey
        Move a key saved by version 1 to the current storage, link it to the configured tenant and
        delete the old file.
    .PARAMETER TimeoutSec
        Seconds to wait for a response (1-600). Default 60.
    .PARAMETER MaximumRetryCount
        How often a request that is safe to repeat is retried (0-10). Default 3.
    .PARAMETER RetryDelaySec
        First retry delay in seconds (1-60); later delays double. Default 2.
    .PARAMETER PageSize
        Records per page for paged searches (1-500). Default 100.
    .PARAMETER BatchSize
        Records per request for bulk operations (1-500). Default 500, the documented maximum.
    .EXAMPLE
        Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (Read-Host 'API key' -AsSecureString)

        Saves the tenant and, on Windows, an encrypted key.
    .EXAMPLE
        Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (Read-Host 'API key' -AsSecureString) -SecretVault 'LocalStore'

        Saves the key in a secret vault. Works on every platform.
    .EXAMPLE
        Set-WaspConfig -MigrateApiKey

        Upgrades a key saved by version 1 on Windows.
    .INPUTS
        None
    .OUTPUTS
        None
    .LINK
        https://www.waspassetcloud.com/Help/Api
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [ValidateNotNullOrEmpty()]
        [string]$BaseUrl,

        [ValidateScript({ if ($_ -is [System.Security.SecureString] -or $_ -is [string]) { $true } else { throw 'ApiKey must be a SecureString.' } })]
        [object]$ApiKey,

        [switch]$AllowCustomHost,

        [ValidateNotNullOrEmpty()]
        [string]$SecretVault,

        [ValidateNotNullOrEmpty()]
        [string]$SecretName,

        [switch]$MigrateApiKey,

        [ValidateRange(1, 600)]
        [int]$TimeoutSec,

        [ValidateRange(0, 10)]
        [int]$MaximumRetryCount,

        [ValidateRange(1, 60)]
        [int]$RetryDelaySec,

        [ValidateRange(1, 500)]
        [int]$PageSize,

        [ValidateRange(1, 500)]
        [int]$BatchSize
    )

    $common = [System.Management.Automation.Cmdlet]::CommonParameters + [System.Management.Automation.Cmdlet]::OptionalCommonParameters
    if (@($PSBoundParameters.Keys | Where-Object { $_ -notin $common }).Count -eq 0) {
        throw 'Nothing to save. Supply at least one setting, for example -BaseUrl.'
    }
    if ($AllowCustomHost -and -not $BaseUrl) { throw '-AllowCustomHost must be used together with -BaseUrl.' }
    if ($MigrateApiKey -and $PSBoundParameters.ContainsKey('ApiKey')) { throw 'Use either -ApiKey or -MigrateApiKey.' }

    $existing = Read-WaspConfig
    $change = @{}
    $baseUri = $null
    if ($BaseUrl) {
        $baseUri = Resolve-WaspBaseUri -BaseUrl $BaseUrl -AllowCustomHost:$AllowCustomHost
        $change['BaseUrl'] = $baseUri.GetLeftPart([System.UriPartial]::Authority)
        $change['AllowCustomHost'] = if ($AllowCustomHost) { $true } else { $null }
    }
    elseif ($existing -and $existing.BaseUrl) {
        $needsTenant = $PSBoundParameters.ContainsKey('ApiKey') -or $MigrateApiKey -or $SecretVault -or $SecretName
        if ($needsTenant) { $baseUri = Resolve-WaspBaseUri -BaseUrl $existing.BaseUrl -AllowCustomHost:($existing.AllowCustomHost -eq $true) }
    }
    foreach ($name in $script:WaspTuningDefaults.Keys) {
        if ($PSBoundParameters.ContainsKey($name)) { $change[$name] = $PSBoundParameters[$name] }
    }

    $secureKey = $null
    if ($PSBoundParameters.ContainsKey('ApiKey')) {
        if ($ApiKey -is [string]) {
            Write-Warning 'The API key was passed as plain text and may be in your command history. Use a SecureString, for example: -ApiKey (Read-Host ''API key'' -AsSecureString).'
        }
        $secureKey = ConvertTo-WaspSecureKey -ApiKey $ApiKey
    }
    if ($MigrateApiKey) {
        $stored = Get-WaspStoredKeyInfo
        if (-not $stored -or $stored.Format -ne 'Legacy') { throw 'There is no API key file from version 1 to migrate.' }
        $text = [System.IO.File]::ReadAllText($stored.Path)
        $secureKey = if (Test-WaspWindowsPlatform) { Unprotect-WaspStoredKey -Protected $text } else { ConvertTo-WaspSecureKey -ApiKey $text }
    }

    $vault = if ($SecretVault) { $SecretVault } elseif ($existing) { $existing.SecretVault } else { $null }
    if ($SecretName -and -not $vault) { throw '-SecretName must be used together with -SecretVault.' }
    $keyChanges = $secureKey -or $SecretVault -or $SecretName
    if ($keyChanges -and -not $baseUri) {
        throw 'An API key is saved for one tenant. Supply -BaseUrl as well.'
    }
    $name = $null
    if ($keyChanges -and $vault) {
        Assert-WaspSecretManagement -SecretVault $vault
        $name = if ($SecretName) { $SecretName }
        elseif ($existing -and $existing.SecretName -and $existing.SecretVault -eq $vault -and $existing.SecretTenant -eq $baseUri.Authority) { $existing.SecretName }
        else { "WaspAssetCloud-$($baseUri.DnsSafeHost)" }
        $change['SecretVault'] = $vault
        $change['SecretName'] = $name
        $change['SecretTenant'] = $baseUri.Authority.ToLowerInvariant()
    }
    elseif ($secureKey -and -not (Test-WaspWindowsPlatform)) {
        Save-WaspApiKey -ApiKey $secureKey -BaseUri $baseUri
    }

    $target = if ($baseUri) { $baseUri.Authority } else { 'request settings' }
    if (-not $PSCmdlet.ShouldProcess($target, 'Save AssetCloud configuration')) { return }

    if ($secureKey) {
        Save-WaspApiKey -ApiKey $secureKey -BaseUri $baseUri -SecretVault $vault -SecretName $name
        if ($MigrateApiKey -and (Test-Path -LiteralPath $stored.Path)) {
            [System.IO.File]::Delete($stored.Path)
        }
    }
    if ($change.Count -gt 0) { Write-WaspConfig -Setting $change }
    Write-Verbose "Configuration saved in '$(Get-WaspDataPath)'."

    if ($BaseUrl -and -not $keyChanges) {
        $stored = Get-WaspStoredKeyInfo
        $boundTo = if ($existing -and $existing.SecretVault) { $existing.SecretTenant } elseif ($stored) { $stored.Tenant } else { $null }
        if ($boundTo -and $boundTo -ne $baseUri.Authority) {
            Write-Warning "The saved API key belongs to '$boundTo' and will not be used for '$($baseUri.Authority)'. Save a key for the new tenant with Set-WaspConfig -ApiKey."
        }
    }
    if ($script:WaspSession) {
        Write-Warning 'This session is connected with Connect-WaspAssetCloud, which takes precedence over saved settings until Disconnect-WaspAssetCloud.'
    }
}
