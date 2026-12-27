function Get-WaspVendorCheckoutStatus {
    <#
    .SYNOPSIS
        Gets the open check-outs of a vendor.
    .DESCRIPTION
        Calls GET public-api/vendors/checkout-status/{VendorNumber}. One object is returned per open
        check-out, and nothing when there is none.

        AssetCloud first tries the exact vendor number, then partial numbers and names. A partial value can
        therefore return check-outs of more than one vendor; check AssigneeNumber.

        Needs the Allow Vendor and Allow Asset permission.
    .PARAMETER VendorNumber
        Value to look up.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspVendorCheckoutStatus -VendorNumber 'V-100'

        Lists the open check-outs.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.CheckoutStatus. The complete API record is in the Raw property.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-vendors-checkout-status-VendorNumber
    #>
    [CmdletBinding()]
    [OutputType('Wasp.CheckoutStatus')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Number')]
        [string]$VendorNumber,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
    }

    process {
        Invoke-WaspCheckoutLookup -Resource 'vendors' -Value $VendorNumber -Context $context -Raw:$Raw -ThrowOnError:$ThrowOnError
    }
}
