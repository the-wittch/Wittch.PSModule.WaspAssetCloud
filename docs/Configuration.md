# Configuration

`Set-WaspConfig` changes only the settings you pass. `Get-WaspConfig` shows them and `Remove-WaspConfig` deletes them.

| Setting | Default | Range | Purpose |
|---|---|---|---|
| `BaseUrl` | | | Tenant address, without a path |
| `AllowCustomHost` | off | | Allow a host outside `waspassetcloud.com`, for on-premise servers |
| `TimeoutSec` | 60 | 1-600 | Time limit for one request |
| `MaximumRetryCount` | 3 | 0-10 | Retries after the first attempt |
| `RetryDelaySec` | 2 | 1-60 | First retry delay. It doubles each time |
| `PageSize` | 100 | 1-500 | Records per page |
| `BatchSize` | 500 | 1-500 | Records per bulk request |
| `SecretVault`, `SecretName` | | | Where the API key is stored |

The tenant address comes from the session, then `WASP_BASE_URL`, then the saved settings.

Settings are stored per user:

- Windows: `%LOCALAPPDATA%\Wittch.PSModule.WaspAssetCloud`
- Linux and macOS: `$XDG_CONFIG_HOME/Wittch.PSModule.WaspAssetCloud`, or `~/.config/Wittch.PSModule.WaspAssetCloud`

## Retries

HTTP 429 is retried for every command, because AssetCloud has not processed the request. Time-outs, connection failures and HTTP 408, 502, 503 and 504 are retried only for commands that read data. Repeating a change could apply it twice.

The module waits as long as the server asks. It gives up if one wait would exceed 60 seconds or the whole request would exceed 5 minutes.

## Large jobs

- `Export-WaspAsset` and `Export-WaspTransaction` download a CSV file in one request. Use them for full exports.
- `Get-WaspAsset -All` passes each page on as it arrives, so memory use stays low in a pipeline. Add `-SortBy` to keep pages stable while data changes.
- A `PageSize` of 500 needs the fewest requests.
- Requests run one at a time. Wasp does not document how many parallel requests are allowed.
- Nothing is cached, so results are always current.

`Tools/Measure-Performance.ps1` times the module without the network. On one Linux computer with PowerShell 7.6, the median of five runs was 0.8 seconds for reading 10,000 assets in 20 pages and 1.5 seconds for preparing 5,000 new assets in 10 requests. Real jobs also wait for the server.
