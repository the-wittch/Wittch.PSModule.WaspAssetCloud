function Test-WaspConnection {
    <#
    .SYNOPSIS
        Checks that the tenant can be reached and accepts the API key.
    .DESCRIPTION
        Calls POST public-api/systeminfo/servertype, a read-only operation that returns the type of
        application at the address. Failures are reported in the result instead of as errors.
    .PARAMETER Quiet
        Return only $true or $false.
    .EXAMPLE
        Test-WaspConnection

        Shows whether the connection works, which product answered and how long it took.
    .EXAMPLE
        if (-not (Test-WaspConnection -Quiet)) { throw 'AssetCloud is not available.' }

        Stops a script early when the service cannot be used.
    .INPUTS
        None
    .OUTPUTS
        Wasp.ConnectionTest, or System.Boolean with -Quiet.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-systeminfo-servertype
    #>
    [CmdletBinding()]
    [OutputType('Wasp.ConnectionTest', [bool])]
    param(
        [switch]$Quiet
    )

    $result = [ordered]@{
        PSTypeName     = 'Wasp.ConnectionTest'
        Connected      = $false
        BaseUrl        = $null
        ServerType     = $null
        IsAssetCloud   = $false
        ApiKeySource   = $null
        ResponseTimeMs = $null
        ErrorId        = $null
        Message        = $null
    }
    try {
        $context = Get-WaspContext
        $result['BaseUrl'] = $context.BaseUri.GetLeftPart([System.UriPartial]::Authority)
        $result['ApiKeySource'] = $context.KeySource
        $clock = [System.Diagnostics.Stopwatch]::StartNew()
        $response = Invoke-WaspApi -Endpoint 'public-api/systeminfo/servertype' -Method POST -ReadOnly -Context $context -ThrowOnError
        $result['ResponseTimeMs'] = [int]$clock.ElapsedMilliseconds
        $result['ServerType'] = [string]$response.Data
        $result['Connected'] = $true
        $result['IsAssetCloud'] = $result['ServerType'] -eq 'MobileAsset'
        $result['Message'] = if ($result['IsAssetCloud']) { 'Connected to AssetCloud.' } else { "Connected, but the server reports '$($result['ServerType'])' instead of AssetCloud." }
    }
    catch {
        $result['ErrorId'] = ([string]$_.FullyQualifiedErrorId).Split(',')[0]
        if ($result['ErrorId'] -notmatch '\AWasp') { $result['ErrorId'] = 'WaspConfiguration' }
        $result['Message'] = $_.Exception.Message
    }

    if ($Quiet) { return $result['Connected'] -and $result['IsAssetCloud'] }
    [pscustomobject]$result
}
