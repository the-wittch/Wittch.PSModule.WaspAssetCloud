function New-WaspMultiQuantityAsset {
    <#
    .SYNOPSIS
        Creates multi-quantity assets.
    .DESCRIPTION
        Calls POST public-api/assets/createMultiQuantityAssets.

        The matching asset type is created at the same time. Add stock afterwards with
        Add-WaspAssetQuantity.

        Needs the Create Inventoried Asset (Multi-Quantity Asset) permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER AssetTag
        The primary identifier of an asset and it must be unique Required, here or in the input
        object.
    .PARAMETER AssetTypeNumber
        It is the Unique Asset Type Number. Required, here or in the input object.
    .PARAMETER AssetTypeDescription
        It is a brief description of Asset Type.
    .PARAMETER DepreciationClassName
        Depreciation Class Name must match an existing Depreciation Class Name.
    .PARAMETER ManufacturerName
        Manufacturer Name must match an existing Manufacturer Name.
    .PARAMETER CategoryDescription
        Category Description must match an existing Category.
    .PARAMETER SupplierNumber
        Supplier Number must match an existing Supplier Number.
    .PARAMETER AssetTypeModelNumber
        It is an Asset Type Model Number.
    .PARAMETER AssetTypeCheckOutDuration
        Asset Type default checkout duration in minutes.
    .PARAMETER AssetTypeLeadTime
        Asset Type lead time in minutes.
    .PARAMETER AssetTypeAutoFillData
        This indicates that when a new asset is added, the asset type data will be auto-filled by
        default.
    .PARAMETER AssetDefaultCost
        This is the Asset's initial (default) cost. Required, here or in the input object.
    .PARAMETER AttachmentsToAdd
        If any attachments are added, you can associate the attachment GUID with this asset type.
    .PARAMETER AttachmentsToDelete
        To update, you need to disassociate (remove) an attachment GUID from the asset type.
    .PARAMETER CustomField
        Custom field values as a hashtable: @{ 'Label' = value }. Text, number and date values go to
        the matching custom field slot.
    .PARAMETER NewDefaultAttachment
        Specify the GUID of the attachment to display by default.
    .PARAMETER IsGroup
        This is the default settings for assets of this type to be groups.
    .PARAMETER TransactAsWhole
        This is the default setting for asset of this type to transact as whole only if they are
        groups.
    .PARAMETER AuditAsWhole
        This is the default setting for asset of this type to audit as whole only if they are
        groups.
    .PARAMETER IncludeEmpty
        Send blank input properties as null, which clears the value. By default blank properties are
        left out.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        New-WaspMultiQuantityAsset -AssetTag 'CABLE-USB-C' -AssetTypeNumber 'CABLE-USB-C' -AssetDefaultCost 4.50 -WhatIf

        Previews creating one multi-quantity asset.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-createMultiQuantityAssets
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$AssetTag,

        [string]$AssetTypeNumber,

        [string]$AssetTypeDescription,

        [string]$DepreciationClassName,

        [string]$ManufacturerName,

        [string]$CategoryDescription,

        [string]$SupplierNumber,

        [string]$AssetTypeModelNumber,

        [int]$AssetTypeCheckOutDuration,

        [int]$AssetTypeLeadTime,

        [bool]$AssetTypeAutoFillData,

        [decimal]$AssetDefaultCost,

        [string[]]$AttachmentsToAdd,

        [string[]]$AttachmentsToDelete,

        [Alias('CustomFields')]
        [System.Collections.IDictionary]$CustomField,

        [string]$NewDefaultAttachment,

        [bool]$IsGroup,

        [bool]$TransactAsWhole,

        [bool]$AuditAsWhole,

        [switch]$IncludeEmpty,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
    }

    process {
        try {
            $record = ConvertTo-WaspRecord -Model 'InventoriedAssetInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'AssetTag', 'AssetTypeNumber', 'AssetDefaultCost' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['AssetTag'], 'Create multi-quantity asset')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['AssetTag'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/assets/createMultiQuantityAssets' -Batch $batch -Parameter $PSBoundParameters
    }
}
