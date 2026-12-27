function New-WaspFilter {
    <#
    .SYNOPSIS
        Creates a server-side filter for the commands that have a -Filter parameter.
    .DESCRIPTION
        Builds one condition. Supply several filters to -Filter to combine them with AND; Wasp
        documents that nested filters and OR are not supported. Nothing is sent by this command.
    .PARAMETER Field
        Field name as returned by the matching Get- command, such as AssetTag or SiteName.
    .PARAMETER Operator
        eq, neq, lt, lte, gt, gte, startswith, endswith, contains or doesnotcontain. The last four
        work on text fields only.
    .PARAMETER Value
        Value to compare with. Use [datetime] and numeric values for date and number fields.
    .EXAMPLE
        Get-WaspAsset -Filter (New-WaspFilter AssetDescription contains 'Dell') -All

        Finds assets whose description contains Dell.
    .EXAMPLE
        $filter = (New-WaspFilter SiteName eq 'Head Office'), (New-WaspFilter AssetPdCost gte 500)
        Get-WaspAsset -Filter $filter -SortBy AssetPdCost -Descending -First 10

        Combines two conditions and returns the ten most expensive matches.
    .INPUTS
        None
    .OUTPUTS
        Wasp.Filter
    .LINK
        https://www.waspassetcloud.com/Help/ResourceModel?modelName=TopLevelFilterType
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Creates an in-memory object only.')]
    [CmdletBinding()]
    [OutputType('Wasp.Filter')]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidatePattern('\A[A-Za-z_][^\x00-\x1F]*\z')]
        [string]$Field,

        [Parameter(Mandatory, Position = 1)]
        [ValidateSet('eq', 'neq', 'lt', 'lte', 'gt', 'gte', 'startswith', 'endswith', 'contains', 'doesnotcontain')]
        [string]$Operator,

        [Parameter(Mandatory, Position = 2)]
        [AllowNull()]
        [AllowEmptyString()]
        [object]$Value
    )

    $filter = [pscustomobject]@{
        Field    = $Field
        Operator = $Operator.ToLowerInvariant()
        Value    = $Value
    }
    $filter.PSObject.TypeNames.Insert(0, 'Wasp.Filter')
    return $filter
}
