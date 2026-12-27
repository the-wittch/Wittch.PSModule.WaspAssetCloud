function Get-WaspLocation {
    <#
    .SYNOPSIS
        Gets locations, by code or with filtering and paging.
    .DESCRIPTION
        By default calls POST public-api/locations/advancedinfosearch. With -SiteName and
        -LocationCode it calls POST public-api/locations/getlocationsbycode, which adds custom
        fields and notes. Use Get-WaspSiteLocation to list all locations of a site.

        Needs the Allow Location permission and access to the site.

        Without -All or -First, one page is returned and a warning tells you if there is more.
    .PARAMETER SiteName
        Site that contains the location.
    .PARAMETER LocationCode
        Exact location codes to look up. Codes are unique only within a site.
    .PARAMETER Basic
        Return only the basic fields, using one POST public-api/locations/search/exact request per
        location.
    .PARAMETER Filter
        One or more filters from New-WaspFilter, evaluated by the server. Several filters are
        combined with AND; the service does not support OR.
    .PARAMETER SortBy
        Field names to sort by on the server. Sorting keeps pages stable while records change.
    .PARAMETER Descending
        Sort in descending order.
    .PARAMETER All
        Return every matching record, fetching pages as needed.
    .PARAMETER First
        Return at most this many records.
    .PARAMETER Page
        Page to start from. The first page is 1.
    .PARAMETER PageSize
        Records per request (1-500; Wasp recommends 100-500). Defaults to the configured PageSize.
    .PARAMETER FilterTimeZone
        Time zone of the date values in -Filter, as a Windows time zone id such as 'Eastern Standard
        Time'.
    .PARAMETER WorkingSiteId
        Limit results to these internal site ids.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspLocation -SiteName 'Head Office' -LocationCode 'IT-1', 'IT-2'

        Looks up two locations of one site.
    .EXAMPLE
        Get-WaspLocation -Filter (New-WaspFilter SiteName eq 'Head Office') -All

        Lists active locations with a server-side filter.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Location
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-advancedinfosearch
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-getlocationsbycode
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-search-exact
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(DefaultParameterSetName = 'Query')]
    [OutputType('Wasp.Location')]
    param(
        [Parameter(Mandatory, ParameterSetName = 'ByCode', ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]$SiteName,

        [Parameter(Mandatory, ParameterSetName = 'ByCode', ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$LocationCode,

        [Parameter(ParameterSetName = 'ByCode')]
        [switch]$Basic,

        [Parameter(ParameterSetName = 'Query')]
        [object[]]$Filter,

        [Parameter(ParameterSetName = 'Query')]
        [string[]]$SortBy,

        [Parameter(ParameterSetName = 'Query')]
        [switch]$Descending,

        [Parameter(ParameterSetName = 'Query')]
        [switch]$All,

        [Parameter(ParameterSetName = 'Query')]
        [ValidateRange(1, 2147483647)]
        [int]$First,

        [Parameter(ParameterSetName = 'Query')]
        [ValidateRange(1, 2147483647)]
        [int]$Page,

        [Parameter(ParameterSetName = 'Query')]
        [ValidateRange(1, 500)]
        [int]$PageSize,

        [Parameter(ParameterSetName = 'Query')]
        [string]$FilterTimeZone,

        [Parameter(ParameterSetName = 'Query')]
        [int[]]$WorkingSiteId,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $keys = New-Object System.Collections.Generic.List[object]
    }

    process {
        foreach ($item in $LocationCode) {
            if (-not [string]::IsNullOrWhiteSpace($item)) {
                $keys.Add([ordered]@{ LocationCode = $item.Trim(); SiteName = $SiteName.Trim() })
            }
        }
    }

    end {
        if ($PSCmdlet.ParameterSetName -eq 'Query') {
            Invoke-WaspPagedQuery -Endpoint 'public-api/locations/advancedinfosearch' -Parameter $PSBoundParameters -TypeName 'Wasp.Location'
            return
        }
        $names = @($keys | ForEach-Object { "$($_.SiteName)/$($_.LocationCode)" })
        if ($Basic) {
            Invoke-WaspSingleLookup -Endpoint 'public-api/locations/search/exact' -Key $keys.ToArray() -KeyName $names -BodyBuilder { param($key) $key } -KeyField 'LocationCode' -Parameter $PSBoundParameters -TypeName 'Wasp.Location'
            return
        }
        Invoke-WaspKeyLookup -Endpoint 'public-api/locations/getlocationsbycode' -Key $keys.ToArray() -KeyName $names -Parameter $PSBoundParameters -TypeName 'Wasp.Location'
    }
}
