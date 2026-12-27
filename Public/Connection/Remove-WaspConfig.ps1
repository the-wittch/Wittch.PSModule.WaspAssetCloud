function Remove-WaspConfig {
    <#
    .SYNOPSIS
        Removes saved AssetCloud configuration for the current user.
    .DESCRIPTION
        Deletes saved settings, the saved API key, or both. A session connection and the WASP_API_KEY
        environment variable are not changed. A secret in a vault is kept unless you add
        -IncludeVaultSecret, because other tools may use it.
    .PARAMETER All
        Remove settings and API key. This is the default.
    .PARAMETER ApiKey
        Remove only the saved API key.
    .PARAMETER BaseUrl
        Remove only the settings file.
    .PARAMETER IncludeVaultSecret
        Also delete the configured secret from its vault.
    .EXAMPLE
        Remove-WaspConfig -WhatIf

        Shows what would be removed.
    .EXAMPLE
        Remove-WaspConfig -ApiKey

        Removes the saved key and keeps the other settings.
    .INPUTS
        None
    .OUTPUTS
        None
    .LINK
        https://www.waspassetcloud.com/Help/Api
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'The switches select a parameter set.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High', DefaultParameterSetName = 'All')]
    param(
        [Parameter(ParameterSetName = 'All')]
        [switch]$All,

        [Parameter(Mandatory, ParameterSetName = 'ApiKeyOnly')]
        [switch]$ApiKey,

        [Parameter(Mandatory, ParameterSetName = 'BaseUrlOnly')]
        [switch]$BaseUrl,

        [Parameter(ParameterSetName = 'All')]
        [Parameter(ParameterSetName = 'ApiKeyOnly')]
        [switch]$IncludeVaultSecret
    )

    $root = Get-WaspDataPath
    $removeKey = $PSCmdlet.ParameterSetName -ne 'BaseUrlOnly'
    $removeSettings = $PSCmdlet.ParameterSetName -ne 'ApiKeyOnly'

    if ($removeKey) {
        $settings = $null
        try { $settings = Read-WaspConfig } catch { Write-Verbose $_.Exception.Message }
        if ($settings -and $settings.SecretVault) {
            if ($IncludeVaultSecret -and $PSCmdlet.ShouldProcess("$($settings.SecretVault)/$($settings.SecretName)", 'Delete secret from vault')) {
                Assert-WaspSecretManagement -SecretVault $settings.SecretVault
                Remove-Secret -Vault $settings.SecretVault -Name $settings.SecretName -ErrorAction Stop
            }
            if (-not $removeSettings -and $PSCmdlet.ShouldProcess('Vault reference in settings', 'Remove AssetCloud configuration')) {
                Write-WaspConfig -Setting @{ SecretVault = $null; SecretName = $null; SecretTenant = $null }
            }
        }
    }

    $files = @()
    if ($removeSettings) { $files += Join-Path $root 'settings.json' }
    if ($removeKey) { $files += (Join-Path $root 'credential.json'), (Join-Path $root 'ApiKey.secure') }
    foreach ($file in $files) {
        if ((Test-Path -LiteralPath $file) -and $PSCmdlet.ShouldProcess($file, 'Remove AssetCloud configuration file')) {
            Remove-Item -LiteralPath $file -Force -Confirm:$false
        }
    }

    if ($removeKey -and -not [string]::IsNullOrWhiteSpace($env:WASP_API_KEY)) {
        Write-Warning 'WASP_API_KEY is still set in this session. Clear it with: Remove-Item Env:WASP_API_KEY'
    }
}
