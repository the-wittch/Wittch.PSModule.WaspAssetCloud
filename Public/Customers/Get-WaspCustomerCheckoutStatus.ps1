function Get-WaspCustomerCheckoutStatus {
    <#
    .SYNOPSIS
        Gets the open check-outs of a customer.
    .DESCRIPTION
        Calls GET public-api/customers/checkout-status/{CustomerNumber}. One object is returned per open
        check-out, and nothing when there is none.

        AssetCloud first tries the exact customer number, then partial numbers and names. A partial value can
        therefore return check-outs of more than one customer; check AssigneeNumber.

        Needs the Allow Customer and Allow Asset permission.
    .PARAMETER CustomerNumber
        Value to look up.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspCustomerCheckoutStatus -CustomerNumber 'C-100'

        Lists the open check-outs.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.CheckoutStatus. The complete API record is in the Raw property.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-customers-checkout-status-CustomerNumber
    #>
    [CmdletBinding()]
    [OutputType('Wasp.CheckoutStatus')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Number')]
        [string]$CustomerNumber,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
    }

    process {
        Invoke-WaspCheckoutLookup -Resource 'customers' -Value $CustomerNumber -Context $context -Raw:$Raw -ThrowOnError:$ThrowOnError
    }
}
