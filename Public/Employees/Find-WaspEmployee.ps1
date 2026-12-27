function Find-WaspEmployee {
    <#
    .SYNOPSIS
        Finds employees by number or name.
    .DESCRIPTION
        Calls POST public-api/employees/infosearch.

        Matches the employee number, first name, last name and full name. Returns at most 500 active
        employees, exact matches first, including the quantity each one has checked out. Needs the
        Allow Employee permission.
    .PARAMETER SearchPattern
        Text to look for anywhere in the searched fields. Wildcards are not used.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Find-WaspEmployee -SearchPattern 'Example'

        Lists the records that contain the text.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Employee
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-infosearch
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Employee')]
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]$SearchPattern,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
    }

    process {
        Invoke-WaspTextSearch -Endpoint 'public-api/employees/infosearch' -Body @{ SearchPattern = $SearchPattern } -Parameter $PSBoundParameters -Context $context -TypeName 'Wasp.Employee' -Cap 500
    }
}
