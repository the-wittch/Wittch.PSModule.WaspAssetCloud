# Status of 2.0.0

| Area | Status |
|---|---|
| Documented operations | 137 of 137 implemented, see [API coverage](docs/API-Coverage.md) |
| Tests | Run by CI on Windows PowerShell 5.1 and on PowerShell 7 for Windows, Linux and macOS |
| Live AssetCloud tenant | Not tested |
| Release | Not published |

## Before the release

1. Check that all CI jobs pass.
2. Run `Tests/Integration` against a sandbox tenant.
3. Try create, update, check-out, check-in, move, dispose and recover in the sandbox.
4. Set the date in `CHANGELOG.md` and publish.

## Questions only Wasp can answer

- What happens to fields that are left out of `updateFixedAssets` and similar calls
- Field names for the `Sync-` commands and `Update-WaspAssetField`
- Accepted values for `FormName` of attachments and `OrderType` of orders
- Request limits per minute and parallel requests
- Whether `asset/history` counts pages from 1, as the help page says, or from 0, as a 2018 sample says
