function Find-WaspContract {
    <#
    .SYNOPSIS
        Finds contracts by number or description.
    .DESCRIPTION
        Calls POST public-api/contracts/infosearch.

        Returns active contracts without their notes; use Get-WaspContract for full detail. Needs
        the Allow Contract permission.
    .PARAMETER SearchPattern
        Text to look for anywhere in the searched fields. Wildcards are not used.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Find-WaspContract -SearchPattern 'Support'

        Lists the records that contain the text.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Contract
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-infosearch
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Contract')]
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
        Invoke-WaspTextSearch -Endpoint 'public-api/contracts/infosearch' -Body @{ SearchString = $SearchPattern } -Parameter $PSBoundParameters -Context $context -TypeName 'Wasp.Contract' -Cap 0 -NoMatchCode -45004
    }
}
