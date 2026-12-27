# Contributing

Open an issue before starting a large change.

## Run the checks

```powershell
Install-Module Pester -MinimumVersion 5.5.0 -Scope CurrentUser
Install-Module PSScriptAnalyzer -MinimumVersion 1.24.0 -Scope CurrentUser

./Tools/Invoke-Tests.ps1 -Coverage
./Tools/Invoke-Analyzer.ps1
./Tools/Update-Documentation.ps1
```

The tests need no tenant. The read-only tests in `Tests/Integration` run only when `WASP_TEST_BASE_URL` and `WASP_TEST_API_KEY` are set; use a sandbox tenant.

## Layout

| Path | Contents |
|---|---|
| `Public/` | One exported command per file, grouped by resource |
| `Private/` | Helpers. `Invoke-WaspApi` sends every request |
| `Data/RequestModels.json` | Field names and types of the documented request models |
| `docs/api-inventory.json` | The documented operations, with sample requests and responses |
| `Tests/Contract/` | Checks each operation against the inventory |
| `Tools/` | Test, documentation, package and benchmark scripts |

## Add an operation

1. Add it to `docs/api-inventory.json` from the Wasp help page. Do not guess fields.
2. Write the command in `Public/<Resource>/` with help that links to that page. Commands that change data need `SupportsShouldProcess`.
3. Add it to `FunctionsToExport` in the manifest.
4. Add its expected request to `Tests/Fixtures/ContractCases.ps1`.
5. Run `Tools/Update-Documentation.ps1`.

Pass `-ReadOnly` to `Invoke-WaspApi` only for operations that change nothing, because those are retried.

Use made-up data in tests, examples and issues.
