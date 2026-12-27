function New-WaspAsset {
    <#
    .SYNOPSIS
        Creates fixed assets.
    .DESCRIPTION
        Calls POST public-api/assets/createFixedAssets.

        A fixed asset is a single, individually tagged item. Use New-WaspMultiQuantityAsset for
        stock-like assets. AssetTransQuantity defaults to 1, which AssetCloud expects for new fixed
        assets.

        Needs the Create Asset permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER AssetTag
        It is the primary identifier of an asset and it will be unique. Required, here or in the
        input object.
    .PARAMETER AssetDescription
        A brief description for the asset.
    .PARAMETER AssetTypeNumber
        This is the identifier of the asset type (for example Laptop, Phone, Text Book). Required,
        here or in the input object.
    .PARAMETER DepartmentCode
        The department in which the asset belongs to.
    .PARAMETER DepartmentName
        The name of the department the asset belongs to.
    .PARAMETER SiteName
        It is a site name where the asset is located. Required, here or in the input object.
    .PARAMETER LocationCode
        It is the location of the asset inside of the site where the asset is located. Required,
        here or in the input object.
    .PARAMETER GroupTag
        This is the unique tag associated with the parent asset (group) the asset belongs to.
    .PARAMETER IsGroup
        If true then the asset will behave as a group and allow other assets to become associated
        with it.
    .PARAMETER TransactAsWhole
        If true then any transaction that applies to this group asset will apply to all associated
        children assets.
    .PARAMETER AuditAsWhole
        If true then any audit performed on this group asset will apply to all associated children
        assets. Put another way, counting this asset during an audit will count everything inside of
        or associated with it.
    .PARAMETER SupplierNumber
        The unique identifier of the vendor the asset was purchased from.
    .PARAMETER AssetSerialNumber
        This is the serial number of the asset, typically unique.
    .PARAMETER ConditionDescription
        This indicates the current condition of the asset, the condition must already exist in the
        system.
    .PARAMETER ManufacturerName
        This is the name of the manufacturer of this asset.
    .PARAMETER AssetModelName
        This is the model number of the asset.
    .PARAMETER CategoryDescription
        This is the category the asset belongs to (for example electronics, laptops, books). The
        category must already exist in the system.
    .PARAMETER CheckoutLength
        This is the length of time the asset is typically checked out.
    .PARAMETER CheckoutLeadTime
        This indicates how much time is needed between when an asset is checked in and when it can
        be checked back out.
    .PARAMETER AssetShouldDepreciate
        If the asset type is depreciable then the individual asset can be set to depreciate by
        setting this flag to true and setting a purchase cost.
    .PARAMETER AssetSalvageValue
        This indicates that the value of the asset will depreciate down to before it should be
        disposed.
    .PARAMETER AssetDepreciationBeginDate
        This is the date from which the asset begins to depreciate.
    .PARAMETER AssetDefaultCost
        For Multi-Quantity assets this is the default cost of the asset. For Fixed Assets, this is
        the purchase cost.
    .PARAMETER NewDefaultAttachment
        This is the name of the attachment to use as the default.
    .PARAMETER AssetTransQuantity
        This is for Multi-Quantity assets. It Indicates the amount/quantity available at the
        location.
    .PARAMETER OwnerNumber
        This is the unique identifier number of the employee who takes ownership of the asset.
    .PARAMETER WarrantyProvider
        This is the provider of the warranty for the asset.
    .PARAMETER WarrantyBeginDate
        This is the date on which the warranty begins.
    .PARAMETER WarrantyEndDate
        This is the date on which the warranty ends.
    .PARAMETER AssetPdPoNumber
        This is the purchase order number of the asset.
    .PARAMETER AssetPdPurchaseDate
        This is the date on which the asset was purchased.
    .PARAMETER AssetPdCost
        This is the cost of the asset when it was purchased.
    .PARAMETER Latitude
        This is the geographical latitude of the asset.
    .PARAMETER Longitude
        This is the geographical longitude of the asset.
    .PARAMETER Altitude
        This is the geographical altitude of the asset.
    .PARAMETER TimeUTC
        The geographical timezone in UTC indicating where the asset is located.
    .PARAMETER Accuracy
        This indicates the accuracy with which the geolocation was captured.
    .PARAMETER CustomField
        Custom field values as a hashtable: @{ 'Label' = value }. Text, number and date values go to
        the matching custom field slot.
    .PARAMETER AttachmentsToAdd
        This is a list of attachment GUIDs to add to this asset. The attachment must exist in the
        system already and this just links the attachment with this asset.
    .PARAMETER AttachmentsToDelete
        This is a list of attachment GUIDs to remove from this asset.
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
        Import-Csv .\NewAssets.csv | New-WaspAsset -WhatIf

        Previews creating one asset per CSV row. Column names must match the parameter names.
    .EXAMPLE
        New-WaspAsset -AssetTag 'LAPTOP-001' -AssetTypeNumber 'LAPTOP' -SiteName 'Head Office' -LocationCode 'IT-1' -CustomField @{ 'Asset Status' = 'In stock' }

        Creates one asset with a custom field value.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-createFixedAssets
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$AssetTag,

        [string]$AssetDescription,

        [string]$AssetTypeNumber,

        [string]$DepartmentCode,

        [string]$DepartmentName,

        [string]$SiteName,

        [string]$LocationCode,

        [string]$GroupTag,

        [bool]$IsGroup,

        [bool]$TransactAsWhole,

        [bool]$AuditAsWhole,

        [string]$SupplierNumber,

        [string]$AssetSerialNumber,

        [string]$ConditionDescription,

        [string]$ManufacturerName,

        [string]$AssetModelName,

        [string]$CategoryDescription,

        [int]$CheckoutLength,

        [int]$CheckoutLeadTime,

        [bool]$AssetShouldDepreciate,

        [decimal]$AssetSalvageValue,

        [datetime]$AssetDepreciationBeginDate,

        [decimal]$AssetDefaultCost,

        [string]$NewDefaultAttachment,

        [decimal]$AssetTransQuantity,

        [string]$OwnerNumber,

        [string]$WarrantyProvider,

        [datetime]$WarrantyBeginDate,

        [datetime]$WarrantyEndDate,

        [string]$AssetPdPoNumber,

        [datetime]$AssetPdPurchaseDate,

        [decimal]$AssetPdCost,

        [decimal]$Latitude,

        [decimal]$Longitude,

        [decimal]$Altitude,

        [datetime]$TimeUTC,

        [decimal]$Accuracy,

        [Alias('CustomFields')]
        [System.Collections.IDictionary]$CustomField,

        [string[]]$AttachmentsToAdd,

        [string[]]$AttachmentsToDelete,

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
            $record = ConvertTo-WaspRecord -Model 'AssetInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'AssetTag', 'AssetTypeNumber', 'SiteName', 'LocationCode' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn -Default @{ AssetTransQuantity = 1 }
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['AssetTag'], 'Create fixed asset')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['AssetTag'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/assets/createFixedAssets' -Batch $batch -Parameter $PSBoundParameters
    }
}
