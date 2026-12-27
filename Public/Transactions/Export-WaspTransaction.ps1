function Export-WaspTransaction {
    <#
    .SYNOPSIS
        Exports transaction history to a CSV file on the server side.
    .DESCRIPTION
        Calls POST public-api/transactions/streamgridrequestcsv, or streamgridrequestarchivecsv with
        -Archive, and streams the result straight to disk. Dates are in UTC unless you convert them.
        Needs the Allow Transaction History permission.
    .PARAMETER Path
        CSV file to create.
    .PARAMETER Archive
        Export transactions that were archived or purged from the live history. The two sets do not
        overlap.
    .PARAMETER FieldTitle
        Columns to export, in order: [ordered]@{ FieldName = 'Column title' }. Without it all fields
        are exported, and Wasp warns that their order and names can change between versions.
    .PARAMETER Filter
        One or more filters from New-WaspFilter, combined with AND.
    .PARAMETER SortBy
        Field names to sort by.
    .PARAMETER Descending
        Sort in descending order.
    .PARAMETER ClientLocalDateTimeField
        Date and time fields to convert from UTC to -TimeZone.
    .PARAMETER DateOnlyField
        Fields that hold only a date. They are formatted without time zone conversion.
    .PARAMETER TimeZone
        Windows time zone id, such as 'Eastern Standard Time', for date filters and
        -ClientLocalDateTimeField.
    .PARAMETER DateFormat
        Format string for -DateOnlyField. The service default is yyyy-MM-dd.
    .PARAMETER DateTimeFormat
        Format string for -ClientLocalDateTimeField. The service default is yyyy-MM-dd HH:mm:ss.
    .PARAMETER WorkingSiteId
        Limit the export to these internal site ids.
    .PARAMETER Force
        Replace an existing file.
    .PARAMETER TimeoutSec
        Seconds to wait for the complete export. Default 600.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .EXAMPLE
        Export-WaspTransaction -Path .\Transactions.csv -Filter (New-WaspFilter AssetTag eq 'LAPTOP-001')

        Exports the live history of one asset.
    .INPUTS
        None
    .OUTPUTS
        System.IO.FileInfo
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-streamgridrequestcsv
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-streamgridrequestarchivecsv
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([System.IO.FileInfo])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,

        [switch]$Archive,

        [System.Collections.IDictionary]$FieldTitle,

        [object[]]$Filter,

        [string[]]$SortBy,

        [switch]$Descending,

        [string[]]$ClientLocalDateTimeField,

        [string[]]$DateOnlyField,

        [string]$TimeZone,

        [string]$DateFormat,

        [string]$DateTimeFormat,

        [int[]]$WorkingSiteId,

        [switch]$Force,

        [ValidateRange(1, 86400)]
        [int]$TimeoutSec = 600,

        [switch]$ThrowOnError
    )

    $target = Resolve-WaspFilePath -Path $Path
    $query = @{}
    foreach ($name in @('Filter', 'SortBy', 'Descending', 'WorkingSiteId')) {
        if ($PSBoundParameters.ContainsKey($name)) { $query[$name] = $PSBoundParameters[$name] }
    }
    if ($TimeZone) { $query['FilterTimeZone'] = $TimeZone }
    $body = New-WaspSearchBody -Parameter $query
    if ($FieldTitle) {
        $body['FieldTitles'] = @(foreach ($field in $FieldTitle.Keys) { [ordered]@{ Key = [string]$field; Value = [string]$FieldTitle[$field] } })
    }
    Add-WaspOptionalValue -Record $body -Parameter $PSBoundParameters -Map ([ordered]@{
            ClientLocalDateTimeFields = 'ClientLocalDateTimeField'
            DateOnlyFields            = 'DateOnlyField'
            ExportDateFormat          = 'DateFormat'
            ExportDateTimeFormat      = 'DateTimeFormat'
        })
    $endpoint = if ($Archive) { 'public-api/transactions/streamgridrequestarchivecsv' } else { 'public-api/transactions/streamgridrequestcsv' }
    if ($PSCmdlet.ShouldProcess($target, 'Export to CSV file')) {
        Save-WaspStream -Endpoint $endpoint -Body $body -Path $target -Force:$Force -TimeoutSec $TimeoutSec -ThrowOnError:$ThrowOnError
    }
}
