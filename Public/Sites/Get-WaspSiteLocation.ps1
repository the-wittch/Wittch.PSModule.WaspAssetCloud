function Get-WaspSiteLocation {
    <#
    .SYNOPSIS
        Lists all locations of one or more sites.
    .DESCRIPTION
        Calls POST public-api/sites/getlocations/{siteName} for one site and POST
        public-api/sites/getlocationsmany for several. Inactive locations are included. AssetCloud
        reports SITE_INVALID both for an unknown site and for a site without locations, so that case
        appears as an error. Needs the Allow Location permission and access to the site.
    .PARAMETER SiteName
        One or more exact site names.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspSiteLocation -SiteName 'Head Office'

        Lists the locations of one site.
    .EXAMPLE
        Get-WaspSite -All | Get-WaspSiteLocation

        Lists the locations of every site with bulk requests.
    .INPUTS
        System.String, or objects with a SiteName property.
    .OUTPUTS
        Wasp.Location
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-getlocations-siteName
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-getlocationsmany
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Location')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$SiteName,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $sites = New-Object System.Collections.Generic.List[string]
    }

    process {
        foreach ($item in $SiteName) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $sites.Add($item.Trim()) }
        }
    }

    end {
        if ($sites.Count -ne 1) {
            Invoke-WaspKeyLookup -Endpoint 'public-api/sites/getlocationsmany' -Key $sites.ToArray() -Parameter $PSBoundParameters -TypeName 'Wasp.Location'
            return
        }
        $response = Invoke-WaspApi -Endpoint "public-api/sites/getlocations/$(ConvertTo-WaspPathSegment -Value $sites[0])" -Method POST -ReadOnly -ThrowOnError:$ThrowOnError
        if ($null -eq $response) { return }
        if ($Raw) { return $response }
        foreach ($row in @(Get-WaspResponseData -Response $response)) {
            Add-WaspTypeName -InputObject $row -TypeName 'Wasp.Location'
        }
    }
}
