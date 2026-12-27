function Save-WaspApiKey {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [System.Security.SecureString]$ApiKey,

        [Parameter(Mandatory)]
        [uri]$BaseUri,

        [string]$SecretVault,

        [string]$SecretName
    )

    if ($SecretVault) {
        Assert-WaspSecretManagement -SecretVault $SecretVault
        Set-Secret -Vault $SecretVault -Name $SecretName -SecureStringSecret $ApiKey -ErrorAction Stop
        return
    }

    if (-not (Test-WaspWindowsPlatform)) {
        throw 'Encrypted key files need Windows DPAPI, which is not available on this platform. Store the key in a vault with -SecretVault (Microsoft.PowerShell.SecretManagement), set the WASP_API_KEY environment variable, or use Connect-WaspAssetCloud for this session only.'
    }

    $payload = [ordered]@{
        SchemaVersion = 2
        Tenant        = $BaseUri.Authority.ToLowerInvariant()
        ProtectedKey  = ConvertFrom-SecureString -SecureString $ApiKey
    }
    $root = Get-WaspDataPath -Create
    Write-WaspFileAtomic -Path (Join-Path $root 'credential.json') -Content (ConvertTo-Json -InputObject ([pscustomobject]$payload))

    $legacy = Join-Path $root 'ApiKey.secure'
    if (Test-Path -LiteralPath $legacy) {
        [System.IO.File]::Delete($legacy)
    }
}
