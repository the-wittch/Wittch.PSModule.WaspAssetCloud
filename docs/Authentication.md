# Authentication

AssetCloud uses an API token, sent as `Authorization: Bearer <token>`. The token has the permissions of its AssetCloud user, so give that user only what the script needs. `Get-Help <command>` names the permission each command needs.

## One session

```powershell
Connect-WaspAssetCloud -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (Read-Host 'API key' -AsSecureString)
```

Nothing is saved.

## Save on Windows

```powershell
Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (Read-Host 'API key' -AsSecureString)
```

The key is encrypted with Windows DPAPI. Only your account on this computer can read it.

## Save on Linux or macOS

There is no DPAPI, so a vault is required. This also works on Windows.

```powershell
Install-Module Microsoft.PowerShell.SecretManagement, Microsoft.PowerShell.SecretStore -Scope CurrentUser
Register-SecretVault -Name LocalStore -ModuleName Microsoft.PowerShell.SecretStore
Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (Read-Host 'API key' -AsSecureString) -SecretVault LocalStore
```

To use a secret that is already in the vault, leave out `-ApiKey` and add `-SecretName`.

## Scheduled jobs and pipelines

Set `WASP_BASE_URL` and `WASP_API_KEY` from your secret store. Do not write them in the script.

## Which key is used

1. The session from `Connect-WaspAssetCloud`
2. `WASP_API_KEY`
3. The configured vault
4. The encrypted file

A key from a vault or file is refused if it was saved for another tenant. `Get-WaspConfig` shows the source in use, never the key.
