# Wittch.PSModule.WaspAssetCloud

[![CI](https://github.com/the-wittch/Wittch.PSModule.WaspAssetCloud/actions/workflows/ci.yml/badge.svg)](https://github.com/the-wittch/Wittch.PSModule.WaspAssetCloud/actions/workflows/ci.yml)
[![PowerShell 5.1 | 7+](https://img.shields.io/badge/PowerShell-5.1%20%7C%207%2B-blue)](#requirements)
[![License: MIT](https://img.shields.io/badge/License-MIT-green)](LICENSE)

PowerShell module for the [WASP AssetCloud](https://www.waspassetcloud.com/Help/Api) REST API. It has a command for each of the 137 operations in Wasp's API documentation; see [API coverage](docs/API-Coverage.md).

This is a community project. It is not made or supported by Wasp Barcode Technologies. The tests use mocked responses, so try new scripts in a sandbox tenant first.

## Requirements

- Windows PowerShell 5.1, or PowerShell 7 on Windows, Linux or macOS
- Your tenant address, such as `https://contoso.waspassetcloud.com`
- An API token from AssetCloud

## Install

Version 2 is in beta and has not been tested against a live tenant. Install it from the PowerShell Gallery:

```powershell
# PowerShell 7.4 or later
Install-PSResource Wittch.PSModule.WaspAssetCloud -Prerelease

# Windows PowerShell 5.1 with PowerShellGet 1.6 or later
Install-Module Wittch.PSModule.WaspAssetCloud -AllowPrerelease -Scope CurrentUser
```

Or load it from source:

```powershell
git clone https://github.com/the-wittch/Wittch.PSModule.WaspAssetCloud
Import-Module ./Wittch.PSModule.WaspAssetCloud/Wittch.PSModule.WaspAssetCloud.psd1
```

To load the clone by name, put it in a folder listed in `$env:PSModulePath`.

## Get started

```powershell
Connect-WaspAssetCloud -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (Read-Host 'API key' -AsSecureString)
Test-WaspConnection

Get-WaspAsset -First 20
Find-WaspAsset -SearchPattern 'Dell'
'LAPTOP-001', 'LAPTOP-002' | Get-WaspAssetByTag

Disconnect-WaspAssetCloud
```

`Connect-WaspAssetCloud` keeps the key in memory. To save it, use `Set-WaspConfig`; see [Authentication](docs/Authentication.md).

## Examples

```powershell
# Export every asset
Get-WaspAsset -All | Export-Csv ./assets.csv -NoTypeInformation

# Filter and sort on the server
Get-WaspAsset -Filter (New-WaspFilter SiteName eq 'Head Office') -SortBy AssetTag -All

# Preview an import, then run it
Import-Csv ./new-assets.csv | New-WaspAsset -WhatIf
Import-Csv ./new-assets.csv | New-WaspAsset

# Check out and check in
Invoke-WaspAssetCheckOut -AssetTag 'LAPTOP-001' -AssigneeType Employee -AssigneeNumber 'E-100'
Invoke-WaspAssetCheckIn -AssetTag 'LAPTOP-001'
```

Commands that change data support `-WhatIf` and `-Confirm`. Commands that delete, dispose or reconcile ask first.

## Documentation

- [Command reference](docs/Command-Reference.md) and [API coverage](docs/API-Coverage.md)
- [Authentication](docs/Authentication.md) and [configuration](docs/Configuration.md)
- [More examples](docs/Examples.md)
- [Troubleshooting](docs/Troubleshooting.md)
- [Upgrading from version 1](docs/Migration.md)
- [Changelog](CHANGELOG.md), [contributing](CONTRIBUTING.md) and [security](SECURITY.md)

## License

MIT, see [LICENSE](LICENSE).
