function Get-WaspHttpClient {
    [CmdletBinding()]
    param()

    if ($script:WaspHttpClient) {
        return $script:WaspHttpClient
    }

    Add-Type -AssemblyName System.Net.Http
    $handler = New-Object System.Net.Http.HttpClientHandler
    # A redirect would send the bearer token to another host.
    $handler.AllowAutoRedirect = $false
    $handler.UseCookies = $false
    $handler.AutomaticDecompression = [System.Net.DecompressionMethods]::GZip -bor [System.Net.DecompressionMethods]::Deflate

    # Older .NET Framework defaults can leave out TLS 1.2.
    if ($PSVersionTable.PSEdition -eq 'Desktop' -and
        [int][System.Net.ServicePointManager]::SecurityProtocol -ne 0 -and
        -not ([System.Net.ServicePointManager]::SecurityProtocol -band [System.Net.SecurityProtocolType]::Tls12) -and
        $handler.PSObject.Properties['SslProtocols']) {
        $handler.SslProtocols = [System.Security.Authentication.SslProtocols]::Tls12
    }

    $client = New-Object System.Net.Http.HttpClient($handler)
    $client.Timeout = [System.Threading.Timeout]::InfiniteTimeSpan
    $script:WaspHttpClient = $client
    return $client
}
