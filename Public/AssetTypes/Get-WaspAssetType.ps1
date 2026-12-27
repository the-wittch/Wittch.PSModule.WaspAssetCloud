function Get-WaspAssetType {
    <#
    .SYNOPSIS
        Gets asset types, by number or with filtering and paging.
    .DESCRIPTION
        By default calls POST public-api/asset-types/advancedinfosearch, which returns active asset
        types. With -AssetTypeNumber it calls POST public-api/asset-types/getassettypesbynumber, and
        with -Simple POST public-api/asset-types/simple/all.

        Needs the Allow Asset Type permission.

        Without -All or -First, one page is returned and a warning tells you if there is more.
    .PARAMETER AssetTypeNumber
        Exact asset type numbers to look up.
    .PARAMETER Simple
        Use the "simple" list of all active asset types. Its documentation describes the result as a
        generic result list, so the entries are returned exactly as received.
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
        Get-WaspAssetType -All

        Lists every active asset type.
    .EXAMPLE
        'LAPTOP', 'PHONE' | Get-WaspAssetType

        Looks up two asset types by number.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.AssetTypeInfo
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-advancedinfosearch
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-getassettypesbynumber
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-simple-all
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(DefaultParameterSetName = 'Query')]
    [OutputType('Wasp.AssetTypeInfo')]
    param(
        [Parameter(Mandatory, ParameterSetName = 'ByNumber', ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$AssetTypeNumber,

        [Parameter(Mandatory, ParameterSetName = 'Simple')]
        [switch]$Simple,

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
        foreach ($item in $AssetTypeNumber) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $keys.Add($item.Trim()) }
        }
    }

    end {
        if ($PSCmdlet.ParameterSetName -eq 'Query') {
            Invoke-WaspPagedQuery -Endpoint 'public-api/asset-types/advancedinfosearch' -Parameter $PSBoundParameters -TypeName 'Wasp.AssetTypeInfo'
            return
        }
        if ($Simple) {
            $response = Invoke-WaspApi -Endpoint 'public-api/asset-types/simple/all' -Method POST -ReadOnly -ThrowOnError:$ThrowOnError
            if ($Raw) { return $response }
            foreach ($entry in @(Get-WaspResponseData -Response $response)) {
                if ($entry.PSObject.Properties['ResultList']) { $entry.ResultList } else { $entry }
            }
            return
        }
        Invoke-WaspKeyLookup -Endpoint 'public-api/asset-types/getassettypesbynumber' -Key $keys.ToArray() -Parameter $PSBoundParameters -TypeName 'Wasp.AssetTypeInfo'
    }
}
