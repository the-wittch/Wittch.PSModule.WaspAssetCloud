function Export-WaspAsset {
    <#
    .SYNOPSIS
        Exports assets to a CSV file on the server side.
    .DESCRIPTION
        Calls POST public-api/assets/streamgridrequestcsvflat, streamgridrequestcsvunique or
        streamgridrequestcsvmqa and streams the result straight to disk. This is the most efficient
        way to export a large tenant: one request, and memory use does not grow with the number of
        assets. Custom fields are included.
    .PARAMETER Path
        CSV file to create.
    .PARAMETER View
        Unique writes each asset once. Flat writes one row per asset and location. MultiQuantity
        writes only multi-quantity assets.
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
        Export-WaspAsset -Path .\Assets.csv

        Exports every asset with all fields.
    .EXAMPLE
        $columns = [ordered]@{ AssetTag = 'Tag'; AssetDescription = 'Description'; SiteName = 'Site' }
        Export-WaspAsset -Path .\Assets.csv -FieldTitle $columns -Filter (New-WaspFilter SiteName eq 'Head Office') -Force

        Exports three named columns for one site and replaces the file.
    .INPUTS
        None
    .OUTPUTS
        System.IO.FileInfo
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-streamgridrequestcsvunique
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-streamgridrequestcsvflat
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-streamgridrequestcsvmqa
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([System.IO.FileInfo])]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,

        [ValidateSet('Unique', 'Flat', 'MultiQuantity')]
        [string]$View = 'Unique',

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
    $endpoint = switch ($View) {
        'Unique' { 'public-api/assets/streamgridrequestcsvunique' }
        'Flat' { 'public-api/assets/streamgridrequestcsvflat' }
        'MultiQuantity' { 'public-api/assets/streamgridrequestcsvmqa' }
    }
    if ($PSCmdlet.ShouldProcess($target, 'Export to CSV file')) {
        Save-WaspStream -Endpoint $endpoint -Body $body -Path $target -Force:$Force -TimeoutSec $TimeoutSec -ThrowOnError:$ThrowOnError
    }
}
