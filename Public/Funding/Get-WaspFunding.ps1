function Get-WaspFunding {
    <#
    .SYNOPSIS
        Gets fundings by name.
    .DESCRIPTION
        Calls POST public-api/funding/getfundingsbyname, which returns header information and notes.
        A name that matches no active funding is absent from the result; when no name matches,
        AssetCloud reports an error.

        Needs the Allow Funding permission. AssetCloud offers no operation that lists every funding;
        use Find-WaspFunding to search.
    .PARAMETER FundingName
        One or more exact values to look up.
    .PARAMETER IncludeAssociation
        Also return the associated assets and restricted sites, using one POST
        public-api/funding/search/exactname request per funding. The result has FundingHeader,
        AssetTags and SiteNames properties.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspFunding -FundingName 'Grant 2026'

        Gets one funding.
    .EXAMPLE
        (Get-WaspFunding -FundingName 'Grant 2026' -IncludeAssociation).AssetTags

        Lists the assets associated with a funding.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Funding
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-getfundingsbyname
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-search-exactname
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Funding')]
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$FundingName,

        [switch]$IncludeAssociation,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $keys = New-Object System.Collections.Generic.List[string]
    }

    process {
        foreach ($item in $FundingName) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $keys.Add($item.Trim()) }
        }
    }

    end {
        if ($IncludeAssociation) {
            Invoke-WaspSingleLookup -Endpoint 'public-api/funding/search/exactname' -Key $keys.ToArray() -BodyBuilder { param($key) @{ SearchString = $key } } -KeyField 'FundingHeader.FundingName' -Parameter $PSBoundParameters -TypeName 'Wasp.FundingDetail'
            return
        }
        Invoke-WaspKeyLookup -Endpoint 'public-api/funding/getfundingsbyname' -Key $keys.ToArray() -Parameter $PSBoundParameters -TypeName 'Wasp.Funding'
    }
}
