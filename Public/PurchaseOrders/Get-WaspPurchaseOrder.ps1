function Get-WaspPurchaseOrder {
    <#
    .SYNOPSIS
        Gets purchase orders, by number or with filtering and paging.
    .DESCRIPTION
        By default calls POST public-api/ac/purchaseorder/purchaseordersearch, which returns
        summaries of active orders. With -PurchaseOrderNumber it calls POST
        public-api/ac/purchaseorder/getordersbynumber, which returns complete orders with their
        lines.

        Needs the Allow Purchase Order permission.

        Without -All or -First, one page is returned and a warning tells you if there is more.
    .PARAMETER PurchaseOrderNumber
        Exact order numbers to look up.
    .PARAMETER Legacy
        Use the obsolete advancedinfosearch endpoint, for servers that do not have its replacement.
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
        Get-WaspPurchaseOrder -Filter (New-WaspFilter OrderStatus eq 'Open') -All

        Lists open orders.
    .EXAMPLE
        (Get-WaspPurchaseOrder -PurchaseOrderNumber 'PO-1001').PurchaseOrderLines

        Shows the lines of one order.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.PurchaseOrder
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-purchaseordersearch
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-getordersbynumber
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-advancedinfosearch
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(DefaultParameterSetName = 'Query')]
    [OutputType('Wasp.PurchaseOrder')]
    param(
        [Parameter(Mandatory, ParameterSetName = 'ByNumber', ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$PurchaseOrderNumber,

        [Parameter(ParameterSetName = 'Query')]
        [switch]$Legacy,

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
        foreach ($item in $PurchaseOrderNumber) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $keys.Add($item.Trim()) }
        }
    }

    end {
        if ($PSCmdlet.ParameterSetName -eq 'Query') {
            $endpoint = if ($Legacy) { 'public-api/ac/purchaseorder/advancedinfosearch' } else { 'public-api/ac/purchaseorder/purchaseordersearch' }
            Invoke-WaspPagedQuery -Endpoint $endpoint -Parameter $PSBoundParameters -TypeName 'Wasp.PurchaseOrder'
            return
        }
        Invoke-WaspKeyLookup -Endpoint 'public-api/ac/purchaseorder/getordersbynumber' -Key $keys.ToArray() -Parameter $PSBoundParameters -TypeName 'Wasp.PurchaseOrder'
    }
}
