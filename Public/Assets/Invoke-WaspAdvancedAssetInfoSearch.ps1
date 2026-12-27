function Invoke-WaspAdvancedAssetInfoSearch {
    <#
    .SYNOPSIS
        Searches assets with one field filter and returns one page (version 1 output).
    .DESCRIPTION
        Calls POST public-api/assets/assetadvancedinfosearch and returns the simplified objects of
        version 1. New scripts should use Get-WaspAsset, which adds sorting, several filters and
        automatic paging. Needs the Allow Asset permission.
    .PARAMETER SearchPattern
        Value to compare the field with.
    .PARAMETER Field
        Field to filter on. Default AssetTag.
    .PARAMETER Operator
        Comparison. Default Equals.
    .PARAMETER PageSize
        Records per page (1-500). Default 100.
    .PARAMETER PageNumber
        Page to return. The first page is 1.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Invoke-WaspAdvancedAssetInfoSearch -SearchPattern 'Dell' -Field AssetDescription -Operator Contains -PageSize 50

        Returns the first 50 matches.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Asset
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-assetadvancedinfosearch
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Asset')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [Alias('AssetTag')]
        [string]$SearchPattern,

        [string]$Field = 'AssetTag',

        [ValidateSet('Equals', 'Contains', 'StartsWith', 'EndsWith', 'NotEquals')]
        [string]$Operator = 'Equals',

        [ValidateRange(1, 500)]
        [int]$PageSize = 100,

        [ValidateRange(1, 2147483647)]
        [int]$PageNumber = 1,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
        $apiOperator = @{ Equals = 'eq'; NotEquals = 'neq'; Contains = 'contains'; StartsWith = 'startswith'; EndsWith = 'endswith' }[$Operator]
    }

    process {
        $body = New-WaspSearchBody -Parameter @{ Filter = @{ Field = $Field; Operator = $apiOperator; Value = $SearchPattern } }
        $body['PageSize'] = $PageSize
        $body['PageNumber'] = $PageNumber
        $response = Invoke-WaspApi -Endpoint 'public-api/assets/assetadvancedinfosearch' -Method POST -Body $body -ReadOnly -Context $context -ThrowOnError:$ThrowOnError
        if ($Raw) { return $response }
        Get-WaspResponseData -Response $response | Format-WaspAssetInfo
    }
}
