function Get-WaspEmployeeCheckoutStatus {
    <#
    .SYNOPSIS
        Gets the open check-outs of an employee.
    .DESCRIPTION
        Calls GET public-api/employees/checkout-status/{EmployeeNumber}. One object is returned per open
        check-out, and nothing when there is none.

        AssetCloud first tries the exact employee number, then partial numbers and names. A partial value can
        therefore return check-outs of more than one employee; check AssigneeNumber.

        Needs the Allow Employee and Allow Asset permission.
    .PARAMETER EmployeeNumber
        Value to look up.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspEmployeeCheckoutStatus -EmployeeNumber 'E-100'

        Lists the open check-outs.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.CheckoutStatus. The complete API record is in the Raw property.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-employees-checkout-status-EmployeeNumber
    #>
    [CmdletBinding()]
    [OutputType('Wasp.CheckoutStatus')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Number')]
        [string]$EmployeeNumber,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
    }

    process {
        Invoke-WaspCheckoutLookup -Resource 'employees' -Value $EmployeeNumber -Context $context -Raw:$Raw -ThrowOnError:$ThrowOnError
    }
}
