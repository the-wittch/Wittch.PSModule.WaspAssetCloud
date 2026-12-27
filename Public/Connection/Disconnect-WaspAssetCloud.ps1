function Disconnect-WaspAssetCloud {
    <#
    .SYNOPSIS
        Ends the session connection and removes its API key from memory.
    .DESCRIPTION
        Clears what Connect-WaspAssetCloud stored and closes open connections. Saved settings, saved
        keys and the WASP_API_KEY environment variable are not changed, so later commands can still
        use them.
    .EXAMPLE
        Disconnect-WaspAssetCloud

        Ends the session connection.
    .INPUTS
        None
    .OUTPUTS
        None
    .LINK
        https://www.waspassetcloud.com/Help/Api
    #>
    [CmdletBinding()]
    param()

    if ($script:WaspSession) {
        $script:WaspSession.ApiKey.Dispose()
        $script:WaspSession = $null
    }
    if ($script:WaspHttpClient) {
        $script:WaspHttpClient.Dispose()
        $script:WaspHttpClient = $null
    }
}
