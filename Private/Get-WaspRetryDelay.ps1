function Get-WaspRetryDelay {
    # Wasp sends its throttle delay as 'WWW-Authenticate: Wasp-OverloadProtection-Reset <seconds>'.
    [CmdletBinding()]
    [OutputType([double])]
    param(
        [Parameter(Mandatory)]
        [int]$Attempt,

        [Parameter(Mandatory)]
        [int]$BaseDelaySec,

        [AllowNull()]
        [System.Collections.IDictionary]$Header
    )

    if ($Header) {
        $retryAfter = [string]$Header['retry-after']
        if ($retryAfter -match '\A\s*(\d{1,6})\s*\z') {
            return [double]$Matches[1]
        }
        $when = [System.DateTimeOffset]::MinValue
        if ($retryAfter -and [System.DateTimeOffset]::TryParse($retryAfter, [cultureinfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::AssumeUniversal, [ref]$when)) {
            return [math]::Max(0, ($when - [System.DateTimeOffset]::UtcNow).TotalSeconds)
        }
        if ([string]$Header['www-authenticate'] -match 'Wasp-OverloadProtection-Reset\s+(\d{1,6}(?:\.\d+)?)') {
            return [math]::Ceiling([double]::Parse($Matches[1], [cultureinfo]::InvariantCulture))
        }
    }

    $ceiling = [math]::Min($script:WaspMaximumRetryDelaySec, $BaseDelaySec * [math]::Pow(2, $Attempt - 1))
    return ($ceiling / 2) + (Get-Random -Minimum 0.0 -Maximum ($ceiling / 2 + 0.001))
}
