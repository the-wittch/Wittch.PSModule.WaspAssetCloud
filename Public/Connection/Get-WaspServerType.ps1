function Get-WaspServerType {
    <#
    .SYNOPSIS
        Gets the type of Wasp application at the configured address.
    .DESCRIPTION
        Calls POST public-api/systeminfo/servertype (or systeminfo/servertype with -Legacy).
        Documented values are MobileAsset for AssetCloud and InventoryControl for InventoryCloud.
    .PARAMETER Legacy
        Use the older address without the public-api prefix.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspServerType

        Returns MobileAsset for an AssetCloud tenant.
    .INPUTS
        None
    .OUTPUTS
        System.String
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-systeminfo-servertype
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-systeminfo-servertype
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [switch]$Legacy,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    $endpoint = if ($Legacy) { 'systeminfo/servertype' } else { 'public-api/systeminfo/servertype' }
    $response = Invoke-WaspApi -Endpoint $endpoint -Method POST -ReadOnly -ThrowOnError:$ThrowOnError
    if ($Raw) { return $response }
    Get-WaspResponseData -Response $response
}
