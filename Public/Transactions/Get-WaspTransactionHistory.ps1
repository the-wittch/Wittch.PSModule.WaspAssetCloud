function Get-WaspTransactionHistory {
    <#
    .SYNOPSIS
        Gets transaction history, with server-side filtering, sorting and paging.
    .DESCRIPTION
        Calls POST public-api/transactions/grid-query/transaction-history-v2. With -ForNotes it
        calls history-public-api, whose records carry the identifier that Get-WaspTransactionNote
        needs. No default sort order is documented for that endpoint, so use -SortBy when you fetch
        several pages.

        Needs the Allow Transaction History permission. Use Get-WaspAssetHistory for the history of
        a single asset.

        Without -All or -First, one page is returned and a warning tells you if there is more.
    .PARAMETER ForNotes
        Return records with a TransactionUniqueIdentitifer (spelled this way by the API). The
        identifier expires after 8 minutes.
    .PARAMETER Legacy
        Use the deprecated first version of the endpoint, which also returns internal ids.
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
        Get-WaspTransactionHistory -Filter (New-WaspFilter TransactionDate gte ([datetime]'2026-01-01')) -SortBy TransactionDate -Descending -First 200

        Returns up to 200 transactions since a date, newest first.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.TransactionHistory
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-grid-query-transaction-history-v2
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-grid-query-history-public-api
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-grid-query-transaction-history
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(DefaultParameterSetName = 'Query')]
    [OutputType('Wasp.TransactionHistory')]
    param(
        [Parameter(ParameterSetName = 'Query')]
        [switch]$ForNotes,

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

    end {
        if ($ForNotes -and $Legacy) { throw '-ForNotes and -Legacy select different endpoints; use one of them.' }
        $endpoint = 'public-api/transactions/grid-query/transaction-history-v2'
        if ($ForNotes) { $endpoint = 'public-api/transactions/grid-query/history-public-api' }
        if ($Legacy) { $endpoint = 'public-api/transactions/grid-query/transaction-history' }
        Invoke-WaspPagedQuery -Endpoint $endpoint -Parameter $PSBoundParameters -TypeName 'Wasp.TransactionHistory'
    }
}
