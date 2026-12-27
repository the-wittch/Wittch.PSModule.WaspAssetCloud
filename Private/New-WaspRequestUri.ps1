function New-WaspRequestUri {
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Only builds an object.')]
    [CmdletBinding()]
    [OutputType([uri])]
    param(
        [Parameter(Mandatory)]
        [uri]$BaseUri,

        [Parameter(Mandatory)]
        [string]$Endpoint
    )

    if ($Endpoint -notmatch '\A(public-api|systeminfo)(/[A-Za-z0-9\-._~!$&''()*+,;=:@%]+)+\z') {
        throw 'The endpoint must be a relative AssetCloud API path such as "public-api/assets/getAssetsByTags".'
    }
    foreach ($segment in $Endpoint.Split('/')) {
        if ([uri]::UnescapeDataString($segment) -in @('.', '..')) {
            throw 'The endpoint must not contain directory traversal segments.'
        }
    }

    $uri = New-Object System.Uri($BaseUri, $Endpoint)
    if ($uri.Scheme -ne 'https' -or $uri.Host -ne $BaseUri.Host -or $uri.Port -ne $BaseUri.Port -or
        $uri.UserInfo -or $uri.Query -or $uri.Fragment -or
        -not $uri.AbsolutePath.StartsWith('/' + $Endpoint.Split('/')[0] + '/', [System.StringComparison]::Ordinal)) {
        throw 'The endpoint resolved outside the configured AssetCloud tenant and was blocked.'
    }
    return $uri
}
