function Resolve-WaspBaseUri {
    [CmdletBinding()]
    [OutputType([uri])]
    param(
        [Parameter(Mandatory)]
        [AllowNull()]
        [AllowEmptyString()]
        [string]$BaseUrl,

        [switch]$AllowCustomHost
    )

    $example = "Expected a tenant root such as 'https://contoso.waspassetcloud.com'."
    if ([string]::IsNullOrWhiteSpace($BaseUrl)) {
        throw "The AssetCloud BaseUrl is empty. $example"
    }

    $text = $BaseUrl.Trim()
    if ($text -notmatch '\A[\x21-\x7E]+\z' -or $text.Contains('\')) {
        throw "The AssetCloud BaseUrl contains invalid characters. $example"
    }
    if ($text -match '\A[a-z][a-z0-9+.\-]*://[^/?#]*@') {
        # Not echoed: it contains a credential.
        throw "The AssetCloud BaseUrl must not contain embedded credentials. $example"
    }
    if ($text -match '\Ahttp://') {
        throw "The AssetCloud BaseUrl must use HTTPS; plain HTTP would expose the API key. $example"
    }
    if ($text -notmatch '\Ahttps://[^/?#]+') {
        throw "The AssetCloud BaseUrl must be an absolute HTTPS URL. $example"
    }
    if ($text.Contains('?') -or $text.Contains('#')) {
        throw "The AssetCloud BaseUrl must not contain a query string or fragment. $example"
    }
    if ($text -match '\Ahttps://[^/]+/+[^/]') {
        throw "The AssetCloud BaseUrl must be the tenant root without a path (not a /Help or /public-api address). $example"
    }

    $uri = $null
    if (-not [uri]::TryCreate($text.TrimEnd('/') + '/', [System.UriKind]::Absolute, [ref]$uri) -or
        $uri.Scheme -ne 'https' -or $uri.UserInfo -or $uri.AbsolutePath -ne '/') {
        throw "The AssetCloud BaseUrl is not a valid tenant root. $example"
    }

    $hostName = $uri.DnsSafeHost.ToLowerInvariant()
    $hostType = [uri]::CheckHostName($hostName)
    if ($hostType -eq [System.UriHostNameType]::Unknown -or $hostName.EndsWith('.') -or $hostName.Contains('_')) {
        throw "The AssetCloud BaseUrl has an invalid host name. $example"
    }
    if ($hostName -match '\A(yourtenant|your-tenant|tenant|example|placeholder)\.') {
        throw "The AssetCloud BaseUrl '$hostName' is a placeholder. Use your own tenant name. $example"
    }

    # Rejects 'evilwaspassetcloud.com' and 'waspassetcloud.com.evil.test'.
    if ($hostName -match '\A[a-z0-9]([a-z0-9\-]{0,61}[a-z0-9])?\.waspassetcloud\.com\z') {
        if ($hostName -match '\A(www|help|support)\.') {
            throw "'$hostName' is a Wasp documentation or marketing site, not a tenant. $example"
        }
        if (-not $uri.IsDefaultPort) {
            throw "Hosted AssetCloud tenants use the standard HTTPS port. $example"
        }
        return $uri
    }

    if ($hostName -eq 'waspassetcloud.com' -or $hostName.EndsWith('.waspassetcloud.com')) {
        throw "'$hostName' is not an AssetCloud tenant host. $example"
    }
    if (-not $AllowCustomHost) {
        throw "'$hostName' is not under waspassetcloud.com. If this is your own on-premise AssetCloud server, repeat the command with -AllowCustomHost to trust it explicitly."
    }
    return $uri
}
