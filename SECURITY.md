# Security

## Report a vulnerability

Use **Report a vulnerability** on the [Security tab](https://github.com/the-wittch/Wittch.PSModule.WaspAssetCloud/security) if it is available. Otherwise open an issue that asks for a private contact, without details. Never post API keys or tenant data.

Report problems in AssetCloud itself to Wasp.

## Supported versions

Only the latest version gets fixes.

## How the module handles API keys

- `Connect-WaspAssetCloud` keeps the key in memory for the session.
- `Set-WaspConfig` saves it in a SecretManagement vault, or on Windows in a DPAPI-encrypted file that only the same user on the same computer can read. It never writes the key as plain text.
- A saved key is used only for its own tenant.
- Requests need HTTPS and a valid certificate. There is no option to turn that off.
- Redirects are not followed.
- The key is removed from errors and is not written to verbose output.

## Limits

- While in use, the key exists as plain text in the memory of the PowerShell process.
- `WASP_API_KEY` is visible to other programs that run as you. It is not tied to a tenant.
- On Linux and macOS, .NET does not encrypt a SecureString in memory.
- Exported CSV files can contain personal data. A cell that starts with `=`, `+`, `-` or `@` may run as a formula in a spreadsheet program.

If a key leaks, revoke it in AssetCloud and save a new one.
