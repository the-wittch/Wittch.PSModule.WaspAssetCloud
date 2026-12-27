function Find-WaspSite {
    <#
    .SYNOPSIS
        Finds sites by name or description.
    .DESCRIPTION
        Calls POST public-api/sites/infosearch. Returns at most 500 active sites, exact name matches
        first, and nothing when no site matches. Needs the Allow Site permission.
    .PARAMETER SearchPattern
        Text to look for anywhere in the name or description.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Find-WaspSite -SearchPattern 'Chicago'

        Lists matching sites.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.SiteSummary. The complete API record is in the Raw property.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-infosearch
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding()]
    [OutputType('Wasp.SiteSummary')]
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
        # -40003: SITE_INVALID
        $rows = Invoke-WaspTextSearch -Endpoint 'public-api/sites/infosearch' -Body @{ SearchPattern = $SearchPattern } -Parameter $PSBoundParameters -Context $context -NoMatchCode -40003
        if ($Raw) { return $rows }
        foreach ($item in $rows) {
            [pscustomobject]@{
                PSTypeName      = 'Wasp.SiteSummary'
                SiteName        = $item.SiteName
                SiteDescription = $item.SiteDescription
                LocationCount   = $item.LocationCount
                SiteNotes       = $item.SiteNotes
                Raw             = $item
            }
        }
    }
}
