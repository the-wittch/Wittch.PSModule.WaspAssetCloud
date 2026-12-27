function ConvertTo-WaspSecureKey {
    [CmdletBinding()]
    [OutputType([System.Security.SecureString])]
    param(
        [Parameter(Mandatory)]
        [AllowNull()]
        [AllowEmptyString()]
        [object]$ApiKey
    )

    if ($ApiKey -is [System.Security.SecureString]) {
        $plain = if ($ApiKey.Length -gt 0) { ConvertFrom-WaspSecureString -SecureString $ApiKey } else { '' }
    }
    elseif ($ApiKey -is [string]) {
        $plain = $ApiKey
    }
    else {
        throw 'The API key must be a SecureString.'
    }

    $plain = $plain.Trim().Trim('"', "'").Trim()
    if ($plain.Length -eq 0) {
        throw 'The API key cannot be empty.'
    }
    # Blocks header injection.
    if ($plain -notmatch '\A[\x21-\x7E]+\z') {
        throw 'The API key contains whitespace or characters that are not valid in an HTTP header.'
    }

    $secure = New-Object System.Security.SecureString
    foreach ($character in $plain.ToCharArray()) {
        $secure.AppendChar($character)
    }
    $secure.MakeReadOnly()
    return $secure
}
