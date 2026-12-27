function Move-WaspAsset {
    <#
    .SYNOPSIS
        Moves assets to another site, location or group.
    .DESCRIPTION
        Calls POST public-api/transactions/public/asset/move.

        Fixed assets need only the destination. Multi-quantity assets also need the source and
        Quantity.

        All-or-nothing: if one record of a request fails validation, none of its assets are moved.

        Needs the Allow Move permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER AssetTag
        The unique identifier of the asset to be moved Required, here or in the input object.
    .PARAMETER FromSiteName
        The site the asset is being moved out of, required for multi-quantity assets
    .PARAMETER FromLocationCode
        The location the asset is being moved out of, required for multi-quantity assets
    .PARAMETER FromGroupTag
        The group the asset is being moved out of, required for multi-quantity assets
    .PARAMETER ToSiteName
        The site the asset is being moved into Required, here or in the input object.
    .PARAMETER ToLocationCode
        The location the asset is being moved into
    .PARAMETER ToGroupTag
        The asset tag of the group the asset is being moved into
    .PARAMETER Quantity
        The amount being moved, required for multi-quantity assets
    .PARAMETER RecordSource
        The device performing the transaction (for example name of kiosk, mobile device, or PC)
    .PARAMETER Note
        Any transaction notes to log with the transaction
    .PARAMETER Condition
        During move transaction, the asset condition could be set. if a valid value is specified,
        then the new asset condition value will be used to update the asset record as well as stored
        into the move transaction history.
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
        Move-WaspAsset -AssetTag 'LAPTOP-001' -ToSiteName 'Branch' -ToLocationCode 'B-12' -WhatIf

        Previews moving one fixed asset.
    .EXAMPLE
        Import-Csv .\Moves.csv | Move-WaspAsset -Note 'Office move' -WhatIf

        Previews a bulk move with the same note on every record.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-public-asset-move
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$AssetTag,

        [string]$FromSiteName,

        [string]$FromLocationCode,

        [string]$FromGroupTag,

        [string]$ToSiteName,

        [string]$ToLocationCode,

        [string]$ToGroupTag,

        [decimal]$Quantity,

        [string]$RecordSource,

        [string]$Note,

        [string]$Condition,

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
            $record = ConvertTo-WaspRecord -Model 'AssetMoveModel' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'AssetTag', 'ToSiteName' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['AssetTag'], 'Move asset')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['AssetTag'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/transactions/public/asset/move' -Batch $batch -Parameter $PSBoundParameters -Atomic
    }
}
