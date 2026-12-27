function Protect-WaspSensitiveText {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Position = 0)]
        [AllowNull()]
        [AllowEmptyString()]
        [string]$Text,

        [AllowNull()]
        [System.Security.SecureString]$ApiKey,

        [ValidateRange(0, 100000)]
        [int]$MaximumLength = 2000
    )

    if ([string]::IsNullOrEmpty($Text)) {
        return ''
    }

    $mask = '***REDACTED***'
    if ($ApiKey -and $ApiKey.Length -gt 0) {
        $plain = ConvertFrom-WaspSecureString -SecureString $ApiKey
        $Text = $Text.Replace($plain, $mask).Replace([uri]::EscapeDataString($plain), $mask)
        $plain = $null
    }

    $Text = $Text -replace '(?i)\b(bearer|basic)\s+[A-Za-z0-9\-._~+/%=]+', "`$1 $mask"
    $Text = $Text -replace '(?i)("?\b(?:authorization|api[-_ ]?key|access[-_ ]?token|refresh[-_ ]?token|client[-_ ]?secret|password|passwd|secret|token)\b"?\s*[:=]\s*)("[^"]*"|''[^'']*''|[^\s,;&}]+)', "`$1$mask"
    # Control characters could rewrite terminal output.
    $Text = $Text -replace '[\x00-\x08\x0B\x0C\x0E-\x1F\x7F\u0080-\u009F]', ''

    if ($Text.Length -gt $MaximumLength) {
        $Text = $Text.Substring(0, $MaximumLength) + '... (truncated)'
    }
    return $Text
}
