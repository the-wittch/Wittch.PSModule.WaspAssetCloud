function Add-WaspAssetQuantity {
    <#
    .SYNOPSIS
        Adds quantity to multi-quantity assets at a location.
    .DESCRIPTION
        Calls POST public-api/assets/AddAssetQuantity.

        Needs the Allow Asset Add permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER AssetTag
        It is the primary identifier of an asset and it will be unique. Required, here or in the
        input object.
    .PARAMETER SiteName
        It is a site name where the asset is located. Required, here or in the input object.
    .PARAMETER LocationCode
        It is the location of the asset inside of the site where the asset is located. Required,
        here or in the input object.
    .PARAMETER GroupTag
        This is the unique tag associated with the parent asset (group) the asset belongs to.
    .PARAMETER SupplierNumber
        The unique identifier of the vendor the asset was purchased from.
    .PARAMETER AssetTransQuantity
        This is for Multi-Quantity assets. It Indicates the amount/quantity available at the
        location. Required, here or in the input object.
    .PARAMETER AssetPdPoNumber
        This is the purchase order number of the asset.
    .PARAMETER AssetPdPurchaseDate
        This is the date on which the asset was purchased.
    .PARAMETER AssetPdCost
        This is the cost of the asset when it was purchased.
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
        Add-WaspAssetQuantity -AssetTag 'CABLE-USB-C' -SiteName 'Head Office' -LocationCode 'STORE-1' -AssetTransQuantity 25 -WhatIf

        Previews adding 25 units to one location.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-AddAssetQuantity
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$AssetTag,

        [string]$SiteName,

        [string]$LocationCode,

        [string]$GroupTag,

        [string]$SupplierNumber,

        [decimal]$AssetTransQuantity,

        [string]$AssetPdPoNumber,

        [datetime]$AssetPdPurchaseDate,

        [decimal]$AssetPdCost,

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
            $record = ConvertTo-WaspRecord -Model 'AssetInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'AssetTag', 'SiteName', 'LocationCode', 'AssetTransQuantity' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['AssetTag'], 'Add asset quantity')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['AssetTag'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/assets/AddAssetQuantity' -Batch $batch -Parameter $PSBoundParameters
    }
}
