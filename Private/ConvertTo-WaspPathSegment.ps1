function ConvertTo-WaspPathSegment {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string]$Value
    )

    $trimmed = $Value.Trim()
    if ($trimmed.Length -eq 0) {
        throw 'A value used in the request path cannot be blank.'
    }
    if ($trimmed -in @('.', '..')) {
        throw "'$trimmed' cannot be used in a request path."
    }
    return [uri]::EscapeDataString($trimmed)
}
