function Get-WaspConfig {
    <#
    .SYNOPSIS
        Shows the current configuration without revealing the API key.
    .DESCRIPTION
        Combines the session connection, environment variables, saved settings and defaults. It does
        not read or decrypt the key, contact a secret vault or send a request.
    .EXAMPLE
        Get-WaspConfig

        Shows the tenant, where the API key comes from and the request limits.
    .INPUTS
        None
    .OUTPUTS
        Wasp.Config
    .LINK
        https://www.waspassetcloud.com/Help/Api
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Config')]
    param()

    $settings = $null
    $stored = $null
    try { $settings = Read-WaspConfig } catch { Write-Error -Message $_.Exception.Message -ErrorId 'WaspConfigurationCorrupted' -Category InvalidData }
    try { $stored = Get-WaspStoredKeyInfo } catch { Write-Error -Message $_.Exception.Message -ErrorId 'WaspCredentialCorrupted' -Category InvalidData }

    $baseUrl = if ($settings) { $settings.BaseUrl } else { $null }
    $baseUrlSource = if ($baseUrl) { 'Settings file' } else { 'None' }
    if (-not [string]::IsNullOrWhiteSpace($env:WASP_BASE_URL)) {
        # An invalid address may contain credentials.
        $trust = $settings -and $settings.AllowCustomHost -eq $true
        try { $baseUrl = (Resolve-WaspBaseUri -BaseUrl $env:WASP_BASE_URL -AllowCustomHost:$trust).GetLeftPart([System.UriPartial]::Authority) } catch { $baseUrl = $null }
        $baseUrlSource = 'Environment (WASP_BASE_URL)'
    }

    $keySource = 'None'
    $keyTenant = $null
    if ($stored) {
        $keySource = if ($stored.Format -eq 'Legacy') { 'User data file (version 1)' } else { 'User data file' }
        $keyTenant = $stored.Tenant
    }
    if ($settings -and $settings.SecretVault) {
        $keySource = "Secret vault ($($settings.SecretVault))"
        $keyTenant = $settings.SecretTenant
    }
    if (-not [string]::IsNullOrWhiteSpace($env:WASP_API_KEY)) {
        $keySource = 'Environment (WASP_API_KEY)'
        $keyTenant = $null
    }
    if ($script:WaspSession) {
        $baseUrl = $script:WaspSession.BaseUrl
        $baseUrlSource = 'Session'
        $keySource = 'Session'
        $keyTenant = $null
    }

    $config = [ordered]@{
        PSTypeName       = 'Wasp.Config'
        BaseUrl          = $baseUrl
        BaseUrlSource    = $baseUrlSource
        DataPath         = Get-WaspDataPath
        ApiKeyConfigured = $keySource -ne 'None'
        ApiKeySource     = $keySource
        ApiKeyTenant     = $keyTenant
        AllowCustomHost  = [bool]$(if ($script:WaspSession) { $script:WaspSession.AllowCustomHost } elseif ($settings) { $settings.AllowCustomHost })
    }
    foreach ($name in $script:WaspTuningDefaults.Keys) {
        $value = if ($script:WaspSession -and $script:WaspSession.Tuning.Contains($name)) { $script:WaspSession.Tuning[$name] } elseif ($settings) { $settings.$name } else { $null }
        $config[$name] = Resolve-WaspTuningValue -Name $name -Value $value
    }
    [pscustomobject]$config
}
