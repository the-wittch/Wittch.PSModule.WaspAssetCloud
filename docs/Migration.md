# Upgrading from version 1

All 13 version 1 commands still exist and accept the same parameters. The differences below can affect scripts.

## Errors

Version 1 returned an object with `Success = $false` when a request failed. Version 2 writes a PowerShell error and returns nothing.

```powershell
# Version 1
$asset = Get-WaspAssetByTag -Tag 'LAPTOP-001'
if ($asset.Success -eq $false) { ... }

# Version 2
$asset = Get-WaspAssetByTag -Tag 'LAPTOP-001' -ErrorAction SilentlyContinue -ErrorVariable problem
if ($problem) { ... }
```

`-ThrowOnError` still stops the command.

## Check-in and check-out

Version 1 sent the wrong request body to these endpoints. Test your scripts in a sandbox tenant before you use them again. Both commands now return one result per asset with `Name`, `Success`, `ResultCode` and `Message`.

## API key

- `Set-WaspConfig -ApiKey` expects a SecureString: `Read-Host 'API key' -AsSecureString`. Plain text still works, with a warning.
- Windows: a version 1 key keeps working for the saved tenant. Run `Set-WaspConfig -MigrateApiKey` to convert it.
- Linux and macOS: version 1 saved the key as plain text, and version 2 does not use that file. Move it to a vault with `Set-WaspConfig -MigrateApiKey -SecretVault <vault>`, or delete it with `Remove-WaspConfig -ApiKey`. Then replace the key in AssetCloud, because the old file may be in backups.
- After you change `BaseUrl` to another tenant, save a key for that tenant.

## Tenant address

- `http://` addresses and addresses with a path are refused.
- On-premise servers need `Set-WaspConfig -BaseUrl <address> -AllowCustomHost`.
- The module no longer includes a sample `Config/settings.json`.

## Newer commands

The old search commands keep their output. For new scripts, `Get-WaspAsset` returns all documented fields and has filters and paging.

| Version 1 | Version 2 alternative |
|---|---|
| `Invoke-WaspAssetInfoSearch` | `Find-WaspAsset` |
| `Invoke-WaspAdvancedAssetInfoSearch` | `Get-WaspAsset -Filter` |
