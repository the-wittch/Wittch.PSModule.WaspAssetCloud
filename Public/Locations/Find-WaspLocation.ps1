function Find-WaspLocation {
    <#
    .SYNOPSIS
        Finds locations by code or description.
    .DESCRIPTION
        Calls POST public-api/locations/infosearch. Returns active locations, codes that start with the
        text first, up to the tenant's maximum page size (500 by default). Needs the Allow Location
        permission and access to the site.
    .PARAMETER SearchPattern
        Text to look for anywhere in the code or description. Empty matches every active location.
    .PARAMETER SiteName
        Limit the search to one site.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Find-WaspLocation -SearchPattern 'IT' -SiteName 'Head Office'

        Lists matching locations of one site.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Location
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-infosearch
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding()]
    [OutputType('Wasp.Location')]
    param(
        [Parameter(ValueFromPipeline)]
        [AllowEmptyString()]
        [string]$SearchPattern = '',

        [string]$SiteName,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
    }

    process {
        $body = @{ LocationCode = $SearchPattern }
        if ($SiteName) { $body['SiteName'] = $SiteName }
        Invoke-WaspTextSearch -Endpoint 'public-api/locations/infosearch' -Body $body -Parameter $PSBoundParameters -Context $context -TypeName 'Wasp.Location'
    }
}
