function Get-WaspAssetCheckoutStatus {
    <#
    .SYNOPSIS
        Gets the open check-outs of an asset.
    .DESCRIPTION
        Calls GET public-api/assets/checkout-status/{AssetTag}. One object is returned per open
        check-out, and nothing when there is none.

        A multi-quantity asset that is checked out to several assignees returns several objects.

        Needs the Allow Asset permission.
    .PARAMETER AssetTag
        Value to look up.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspAssetCheckoutStatus -AssetTag 'LAPTOP-001'

        Lists the open check-outs.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.CheckoutStatus. The complete API record is in the Raw property.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-assets-checkout-status-AssetTag
    #>
    [CmdletBinding()]
    [OutputType('Wasp.CheckoutStatus')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Tag')]
        [string]$AssetTag,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
    }

    process {
        Invoke-WaspCheckoutLookup -Resource 'assets' -Value $AssetTag -Context $context -Raw:$Raw -ThrowOnError:$ThrowOnError
    }
}
