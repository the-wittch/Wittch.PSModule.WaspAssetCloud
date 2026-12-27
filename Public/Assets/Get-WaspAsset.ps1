function Get-WaspAsset {
    <#
    .SYNOPSIS
        Gets assets, with server-side filtering, sorting and paging.
    .DESCRIPTION
        Calls POST public-api/assets/assetadvancedinfosearch, which returns active assets including
        site, location, owner and check-out values. With -AssetTag it calls POST
        public-api/assets/getAssetsByTags instead; that lookup does not return location values.

        Objects keep the documented field names, so they can be changed and piped to Set-WaspAsset.
        Needs the Allow Asset permission.

        Without -All or -First, one page is returned and a warning tells you if there is more.
    .PARAMETER AssetTag
        Exact asset tags to look up.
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
    .PARAMETER IncludeAttachment
        Also return attachment information.
    .PARAMETER IncludeGeoLocation
        Also return the last recorded position.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspAsset -All | Export-Csv .\Assets.csv -NoTypeInformation

        Exports all active assets page by page. For very large tenants Export-WaspAsset streams a
        CSV file in one request.
    .EXAMPLE
        Get-WaspAsset -Filter (New-WaspFilter SiteName eq 'Head Office'), (New-WaspFilter AssetPdCost gt 1000) -SortBy AssetTag -All

        Combines two filters on the server.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.AssetInfo
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-assetadvancedinfosearch
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-getAssetsByTags
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(DefaultParameterSetName = 'Query')]
    [OutputType('Wasp.AssetInfo')]
    param(
        [Parameter(Mandatory, ParameterSetName = 'ByTag', ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Tag')]
        [string[]]$AssetTag,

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

        [Parameter(ParameterSetName = 'Query')]
        [switch]$IncludeAttachment,

        [Parameter(ParameterSetName = 'Query')]
        [switch]$IncludeGeoLocation,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $keys = New-Object System.Collections.Generic.List[string]
    }

    process {
        foreach ($item in $AssetTag) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $keys.Add($item.Trim()) }
        }
    }

    end {
        if ($PSCmdlet.ParameterSetName -eq 'Query') {
            Invoke-WaspPagedQuery -Endpoint 'public-api/assets/assetadvancedinfosearch' -Parameter $PSBoundParameters -TypeName 'Wasp.AssetInfo'
            return
        }
        Invoke-WaspKeyLookup -Endpoint 'public-api/assets/getAssetsByTags' -Key $keys.ToArray() -Parameter $PSBoundParameters -TypeName 'Wasp.AssetInfo'
    }
}
