function Get-WaspVendor {
    <#
    .SYNOPSIS
        Gets vendors, by number or with filtering and paging.
    .DESCRIPTION
        By default calls POST public-api/vendors/advancedinfosearch. With -VendorNumber it calls
        POST public-api/vendors/getvendorbynumber, which returns custom fields, addresses, phone
        numbers and notes.

        Needs the Allow Vendor permission.

        Without -All or -First, one page is returned and a warning tells you if there is more.
    .PARAMETER VendorNumber
        Exact vendor numbers to look up.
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
        Get-WaspVendor -VendorNumber 'V-100'

        Gets one vendor with full detail.
    .EXAMPLE
        Get-WaspVendor -Filter (New-WaspFilter VendorName contains 'Exam') -First 25

        Returns the first 25 matches of a server-side filter.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Vendor
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-vendors-advancedinfosearch
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-vendors-getvendorbynumber
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(DefaultParameterSetName = 'Query')]
    [OutputType('Wasp.Vendor')]
    param(
        [Parameter(Mandatory, ParameterSetName = 'ByNumber', ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$VendorNumber,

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
        foreach ($item in $VendorNumber) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $keys.Add($item.Trim()) }
        }
    }

    end {
        if ($PSCmdlet.ParameterSetName -eq 'Query') {
            Invoke-WaspPagedQuery -Endpoint 'public-api/vendors/advancedinfosearch' -Parameter $PSBoundParameters -TypeName 'Wasp.Vendor'
            return
        }
        Invoke-WaspKeyLookup -Endpoint 'public-api/vendors/getvendorbynumber' -Key $keys.ToArray() -Parameter $PSBoundParameters -TypeName 'Wasp.Vendor'
    }
}
