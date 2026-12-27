function Connect-WaspAssetCloud {
    <#
    .SYNOPSIS
        Connects this PowerShell session to an AssetCloud tenant.
    .DESCRIPTION
        Keeps the tenant address and API key in memory for this session only. Nothing is saved.
        While connected, the session settings take precedence over saved settings and the
        WASP_API_KEY environment variable.

        The address is validated, but no request is sent. Use Test-WaspConnection to check the key.
        Use Set-WaspConfig to save a connection permanently.
    .PARAMETER BaseUrl
        Tenant root, such as https://contoso.waspassetcloud.com. Defaults to the saved tenant.
    .PARAMETER ApiKey
        API key as a SecureString. Without it, the key comes from WASP_API_KEY, the configured
        secret vault or the encrypted file, provided it was saved for this tenant.
    .PARAMETER AllowCustomHost
        Trust a host outside waspassetcloud.com. Use only for your own on-premise AssetCloud server.
    .PARAMETER TimeoutSec
        Seconds to wait for a response during this session.
    .PARAMETER MaximumRetryCount
        How often a request that is safe to repeat is retried during this session. 0 turns retries off.
    .EXAMPLE
        Connect-WaspAssetCloud -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (Read-Host 'API key' -AsSecureString)

        Connects interactively without showing or saving the key.
    .EXAMPLE
        $key = Get-Secret -Vault 'Automation' -Name 'WaspAssetCloud'
        Connect-WaspAssetCloud -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey $key

        Connects an unattended script with a key from a secret vault.
    .INPUTS
        None
    .OUTPUTS
        Wasp.Connection
    .LINK
        https://www.waspassetcloud.com/Help/Api
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Connection')]
    param(
        [ValidateNotNullOrEmpty()]
        [string]$BaseUrl,

        [ValidateNotNull()]
        [System.Security.SecureString]$ApiKey,

        [switch]$AllowCustomHost,

        [ValidateRange(1, 600)]
        [int]$TimeoutSec,

        [ValidateRange(0, 10)]
        [int]$MaximumRetryCount
    )

    $settings = Read-WaspConfig
    if (-not $BaseUrl) {
        if (-not $settings -or -not $settings.BaseUrl) {
            throw 'No tenant is saved. Supply -BaseUrl https://<tenant>.waspassetcloud.com.'
        }
        $BaseUrl = $settings.BaseUrl
        $AllowCustomHost = $settings.AllowCustomHost -eq $true
    }
    $baseUri = Resolve-WaspBaseUri -BaseUrl $BaseUrl -AllowCustomHost:$AllowCustomHost

    if ($ApiKey) {
        $credential = [pscustomobject]@{ ApiKey = (ConvertTo-WaspSecureKey -ApiKey $ApiKey); Source = 'Session' }
    }
    else {
        $credential = Get-WaspApiKey -BaseUri $baseUri -Setting $settings
    }

    $tuning = @{}
    foreach ($name in @('TimeoutSec', 'MaximumRetryCount')) {
        if ($PSBoundParameters.ContainsKey($name)) { $tuning[$name] = $PSBoundParameters[$name] }
    }
    $script:WaspSession = [pscustomobject]@{
        BaseUrl         = $baseUri.GetLeftPart([System.UriPartial]::Authority)
        AllowCustomHost = [bool]$AllowCustomHost
        ApiKey          = $credential.ApiKey
        Source          = $credential.Source
        Tuning          = $tuning
    }

    [pscustomobject]@{
        PSTypeName   = 'Wasp.Connection'
        BaseUrl      = $script:WaspSession.BaseUrl
        ApiKeySource = $credential.Source
        SessionOnly  = $true
    }
}
