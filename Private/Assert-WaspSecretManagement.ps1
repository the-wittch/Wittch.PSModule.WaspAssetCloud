function Assert-WaspSecretManagement {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$SecretVault
    )

    if (-not (Get-Command -Name 'Get-Secret' -ErrorAction SilentlyContinue)) {
        throw "Secret vault '$SecretVault' is configured, but Microsoft.PowerShell.SecretManagement is not installed. Install it with: Install-Module Microsoft.PowerShell.SecretManagement"
    }
}
