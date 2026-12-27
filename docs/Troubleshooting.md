# Troubleshooting

Start with `Test-WaspConnection` and `Get-WaspConfig`. Add `-Verbose` to any command to see its requests and retries.

Every error has an ID and details:

```powershell
$Error[0].FullyQualifiedErrorId
$Error[0].TargetObject
```

| Error ID | Meaning | What to do |
|---|---|---|
| `WaspAuthenticationFailed` | The key was not accepted | Check that the key is current and belongs to this tenant |
| `WaspPermissionDenied` | The API user may not do this | Give its role the permission named in `Get-Help` |
| `WaspNotFound` | The address or record does not exist | Check the tenant address and the identifier |
| `WaspRateLimited` | Too many requests | Wait, or raise `MaximumRetryCount` |
| `WaspTimeout` | No answer in time | Raise `TimeoutSec`, or ask for fewer records |
| `WaspRedirectBlocked` | The server sent a redirect | Use the exact tenant address, without a path |
| `WaspCertificateFailure` | The TLS connection is not trusted | Check the clock, proxy and root certificates |
| `WaspDnsFailure` | The host name is unknown | Check the spelling of the tenant name |
| `WaspUnexpectedContentType` | A web page came back instead of JSON | Check the address, and any proxy that needs a sign-in |
| `WaspInvalidInput` | A record could not be built | Correct the row named in the message. The other rows were sent |
| `WaspRepeatedPage` | The server returned the same page twice | Add `-SortBy` |

## The change may or may not have been applied

The connection broke after a change was sent. Look at the record in AssetCloud before you run the command again. `TargetObject.OutcomeUnknown` is `$true` in this case.

## Only some records came back

Without `-All` or `-First`, the `Get-` commands return one page and show a warning. `Find-` commands return at most 500 records, because their endpoints have no paging.

## A department or funding search shows an error when nothing matches

AssetCloud answers these searches with a general error code. The module cannot tell it apart from a real failure, so it shows the message.

## Decimal numbers in CSV files are rejected

Use a point, as in `12.50`. With a comma, `1,5` could be read as 15.
