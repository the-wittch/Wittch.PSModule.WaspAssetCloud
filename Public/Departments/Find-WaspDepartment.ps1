function Find-WaspDepartment {
    <#
    .SYNOPSIS
        Finds departments by code or name.
    .DESCRIPTION
        Calls POST public-api/departments/infosearch.

        Without a pattern it lists the active departments, up to 500. Only the code and name are
        returned. When nothing matches, AssetCloud reports an invalid department, which appears as
        an error. Needs the Allow Department permission.
    .PARAMETER SearchPattern
        Text to look for anywhere in the searched fields. Wildcards are not used.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Find-WaspDepartment -SearchPattern 'IT'

        Lists the records that contain the text.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Department
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-departments-infosearch
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Department')]
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    param(
        [Parameter(ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [AllowEmptyString()]
        [string]$SearchPattern = '',

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
    }

    process {
        Invoke-WaspTextSearch -Endpoint 'public-api/departments/infosearch' -Body @{ SearchPattern = $SearchPattern } -Parameter $PSBoundParameters -Context $context -TypeName 'Wasp.Department' -Cap 500
    }
}
