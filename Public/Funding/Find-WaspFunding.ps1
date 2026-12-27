function Find-WaspFunding {
    <#
    .SYNOPSIS
        Finds fundings by name or description.
    .DESCRIPTION
        Calls POST public-api/funding/fundinginfosearch.

        Returns active fundings with their notes. When nothing matches, AssetCloud reports an
        invalid funding, which appears as an error. Needs the Allow Funding permission.
    .PARAMETER SearchPattern
        Text to look for anywhere in the searched fields. Wildcards are not used.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Find-WaspFunding -SearchPattern 'Grant'

        Lists the records that contain the text.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Funding
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-fundinginfosearch
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Funding')]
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
        Invoke-WaspTextSearch -Endpoint 'public-api/funding/fundinginfosearch' -Body @{ SearchString = $SearchPattern } -Parameter $PSBoundParameters -Context $context -TypeName 'Wasp.Funding' -Cap 0
    }
}
