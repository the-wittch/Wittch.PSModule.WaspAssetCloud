function Get-WaspEmployeeByRfScan {
    <#
    .SYNOPSIS
        Finds the employee that matches a scanned badge.
    .DESCRIPTION
        Calls POST public-api/employees/GetEmployeeByRfScanAsync, a read-only lookup that matches the
        scanned value against the employee number.
    .PARAMETER UserIdentifier
        Scanned value.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspEmployeeByRfScan -UserIdentifier 'E-100'

        Returns the matching employee, or an error when there is none.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Employee
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-GetEmployeeByRfScanAsync
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Employee')]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [string]$UserIdentifier,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
    }

    process {
        $response = Invoke-WaspApi -Endpoint 'public-api/employees/GetEmployeeByRfScanAsync' -Method POST -Body @{ UserIdentifier = $UserIdentifier } -ReadOnly -Context $context -ThrowOnError:$ThrowOnError
        if ($null -eq $response) { return }
        if ($Raw) { return $response }
        foreach ($row in @(Get-WaspResponseData -Response $response)) {
            Add-WaspTypeName -InputObject $row -TypeName 'Wasp.Employee'
        }
    }
}
