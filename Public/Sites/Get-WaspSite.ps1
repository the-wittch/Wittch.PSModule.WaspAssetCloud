function Get-WaspSite {
    <#
    .SYNOPSIS
        Gets sites, by name or with filtering and paging.
    .DESCRIPTION
        By default calls POST public-api/sites/advancedinfosearch. With -SiteName it calls POST
        public-api/sites/getsitesbyname, which adds the location count, notes and custom fields.

        Needs the Allow Site permission.

        Without -All or -First, one page is returned and a warning tells you if there is more.
    .PARAMETER SiteName
        Exact site names to look up.
    .PARAMETER Basic
        Return only the basic fields, using one POST public-api/sites/search/exact request per name.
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
        Get-WaspSite -All

        Lists every active site.
    .EXAMPLE
        Get-WaspSite -SiteName 'Head Office'

        Gets one site.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Site
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-advancedinfosearch
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-getsitesbyname
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-search-exact
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(DefaultParameterSetName = 'Query')]
    [OutputType('Wasp.Site')]
    param(
        [Parameter(Mandatory, ParameterSetName = 'ByName', ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$SiteName,

        [Parameter(ParameterSetName = 'ByName')]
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
        $keys = New-Object System.Collections.Generic.List[string]
    }

    process {
        foreach ($item in $SiteName) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $keys.Add($item.Trim()) }
        }
    }

    end {
        if ($PSCmdlet.ParameterSetName -eq 'Query') {
            Invoke-WaspPagedQuery -Endpoint 'public-api/sites/advancedinfosearch' -Parameter $PSBoundParameters -TypeName 'Wasp.Site'
            return
        }
        if ($Basic) {
            Invoke-WaspSingleLookup -Endpoint 'public-api/sites/search/exact' -Key $keys.ToArray() -BodyBuilder { param($key) @{ SearchString = $key } } -KeyField 'SiteName' -Parameter $PSBoundParameters -TypeName 'Wasp.Site'
            return
        }
        Invoke-WaspKeyLookup -Endpoint 'public-api/sites/getsitesbyname' -Key $keys.ToArray() -Parameter $PSBoundParameters -TypeName 'Wasp.Site'
    }
}
