# Audit of version 1

Reviewed at commit `c255185`: 13 commands, 12 private functions, one CI job, no automated tests. "Fixed" means fixed in 2.0.0 and covered by a test, unless noted.

## Security

| # | Severity | Finding | Impact | Remedy | Status |
|---|---|---|---|---|---|
| S1 | High | On Linux and macOS the API key was saved as plain text | Anyone who can read the file or a backup gets the key | Vault required there, no plain-text fallback | Fixed |
| S2 | High | `http://` addresses were accepted | The key could cross the network unencrypted | HTTPS required when saving and before each request | Fixed |
| S3 | High | A saved key was sent to whatever tenant was configured | Changing `BaseUrl` sent the key to another host | Keys are tied to their tenant | Fixed |
| S4 | Medium | Unknown hosts caused only a warning | A typing error could expose the key | Other hosts need `-AllowCustomHost` | Fixed |
| S5 | Medium | Redirects were followed by default | Requests could end up at another host | Redirects are off | Fixed |
| S6 | Medium | The README showed keys as visible text | Keys end up in the command history | SecureString everywhere, warning for plain text | Fixed |
| S7 | Low | Server text was shown unfiltered | Errors could repeat a key or control characters | Error text is filtered | Fixed |

## API correctness

| # | Severity | Finding | Impact | Remedy | Status |
|---|---|---|---|---|---|
| A1 | High | Check-in and check-out sent the audit request model | The calls do not match the documented contract | Rewritten to the documented models | Fixed |
| A2 | High | Advanced search sent operators such as `Equals` | Filters are not documented to work | Mapped to `eq`, `contains` and so on | Fixed |
| A3 | Medium | Check-out status read fields that are not in the API | Assignee names were always empty | Uses the documented name fields | Fixed |
| A4 | Medium | 10 of 137 documented operations were called | Most of the API was not available | One command per operation | Fixed |
| A5 | Medium | JSON depth was limited to 10 without a check | Deep records were cut off silently | Depth is checked and an error is raised | Fixed |

## Reliability and design

| # | Severity | Finding | Impact | Remedy | Status |
|---|---|---|---|---|---|
| R1 | High | Failures were returned as normal objects | Scripts could treat a failure as data | Failures are PowerShell errors | Fixed, breaking |
| R2 | Medium | No retries and no handling of throttling | Long jobs stopped at the first 429 | Retries for safe requests | Fixed |
| R3 | Medium | No paging helper | Large tenants needed manual loops | `-All`, `-First` and `-Page` | Fixed |
| R4 | Low | Settings were read again for each piped record | Slow, and settings could change halfway | Read once per command | Fixed |
| R5 | Low | Settings were written directly to the file | An interrupted write could damage it | Written to a temporary file first | Fixed, not tested |

## Project

| # | Severity | Finding | Impact | Remedy | Status |
|---|---|---|---|---|---|
| P1 | High | No automated tests | Errors such as A1 went unnoticed | Unit and contract tests | Fixed |
| P2 | Medium | CI ran only on Ubuntu, and only checked import | Windows PowerShell 5.1 was never tested | Four platforms, analyzer, coverage | Added, first run pending |
| P3 | Low | Help links were not valid `.LINK` addresses | `Get-Help -Online` did not work | Links go to the Wasp page | Fixed |
| P4 | Low | No changelog, security policy or contribution guide | | Added | Fixed |
