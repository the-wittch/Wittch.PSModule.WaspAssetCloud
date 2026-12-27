function Find-WaspAssetType {
    <#
    .SYNOPSIS
        Finds asset types by number or description.
    .DESCRIPTION
        Calls POST public-api/asset-types/infosearch. Returns at most 500 records and includes inactive
        types. Needs the Allow Asset Type permission.
    .PARAMETER SearchPattern
        Text to look for anywhere in the number or description. Empty lists all types, up to 500.
    .PARAMETER AssetClass
        Unknown (all classes), FixedAsset or InventoryAsset.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Find-WaspAssetType -SearchPattern 'LAP' -AssetClass FixedAsset

        Lists fixed asset types that contain LAP.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.AssetType. The complete API record is in the Raw property.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-infosearch
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding()]
    [OutputType('Wasp.AssetType')]
    param(
        [Parameter(ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [AllowEmptyString()]
        [string]$SearchPattern = '',

        [ValidateSet('Unknown', 'FixedAsset', 'InventoryAsset')]
        [string]$AssetClass = 'Unknown',

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
        $classValue = @{ Unknown = 0; FixedAsset = 1; InventoryAsset = 2 }[$AssetClass]
    }

    process {
        $rows = Invoke-WaspTextSearch -Endpoint 'public-api/asset-types/infosearch' -Body @{ SearchPattern = $SearchPattern; AssetClass = $classValue } -Parameter $PSBoundParameters -Context $context
        if ($Raw) { return $rows }
        foreach ($item in $rows) {
            [pscustomobject]@{
                PSTypeName           = 'Wasp.AssetType'
                AssetTypeNumber      = $item.AssetTypeNumber
                AssetTypeDescription = $item.AssetTypeDescription
                AssetClass           = $item.AssetClass
                ManufacturerName     = $item.ManufacturerName
                CategoryDescription  = $item.CategoryDescription
                ModelNumber          = $item.AssetTypeModelNumber
                AssetCount           = $item.AssetCount
                HasAttachment        = $item.HasAttachment
                Raw                  = $item
            }
        }
    }
}
