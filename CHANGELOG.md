# Changelog

Versions follow [Semantic Versioning](https://semver.org/).

## 2.0.0-beta1 - 2026-12-27

### Added

- Commands for all 137 operations in Wasp's AssetCloud API documentation. The [command reference](docs/Command-Reference.md) lists all 110 commands.
- `Connect-WaspAssetCloud`, `Disconnect-WaspAssetCloud` and `Test-WaspConnection`.
- Paging with `-All`, `-First` and `-Page`, and server-side filters with `New-WaspFilter`.
- Bulk input from CSV files and the pipeline, with one result per record.
- API keys in Microsoft.PowerShell.SecretManagement vaults.
- Automatic retries, including Wasp's throttling header.
- Unit and contract tests, CI on Windows, Linux and macOS, and a package script.

### Changed

- **Breaking:** a failed request writes an error. It no longer returns an object with `Success = $false`.
- **Breaking:** `BaseUrl` must use HTTPS. Hosts outside `waspassetcloud.com` need `-AllowCustomHost`.
- **Breaking:** a saved key works only for the tenant it was saved for.
- **Breaking:** key files are no longer used on Linux and macOS.
- **Breaking:** check-in and check-out return one `Wasp.OperationResult` per asset.
- `Set-WaspConfig -ApiKey` takes a SecureString. Plain text still works, with a warning.

### Fixed

- Check-in and check-out sent the body of the audit endpoint. They now send the documented fields.
- `Invoke-WaspAdvancedAssetInfoSearch` sent operator names that the API does not document.
- Check-out status read assignee fields that the API does not return.
- Tags and numbers with `/` or spaces are escaped in addresses.
- Deeply nested bodies were cut off, and one-item lists could turn into single values.

### Security

- Redirects are not followed, so the API key is not sent to another host.
- API keys are removed from error messages.
- On Linux and macOS, version 1 stored the key as plain text. See [Migration](docs/Migration.md).

## 1.0.0

First version, with 13 commands.
