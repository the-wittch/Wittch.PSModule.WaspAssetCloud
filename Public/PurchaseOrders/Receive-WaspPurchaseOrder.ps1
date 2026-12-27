function Receive-WaspPurchaseOrder {
    <#
    .SYNOPSIS
        Receives items on purchase orders.
    .DESCRIPTION
        Calls POST public-api/ac/purchaseorder/receive-public.

        The units received must match the units on the order.

        Needs the Allow Receive permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER PurchaseOrderNumber
        Unique purchase order number. Required, here or in the input object.
    .PARAMETER RecordSource
        Name of the device or system making the change.
    .PARAMETER ReceiptDate
        Date of receipt.
    .PARAMETER Notes
        Notes stored with the receipt.
    .PARAMETER ReceiveLines
        Received lines: objects or hashtables with AssetTag, SiteName, LocationCode and Quantity.
        Required, here or in the input object.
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
        $lines = @(
            @{ AssetTag = 'CABLE-USB-C'; SiteName = 'Head Office'; LocationCode = 'STORE-1'; Quantity = 50 }
        )
        Receive-WaspPurchaseOrder -PurchaseOrderNumber 'PO-1001' -ReceiveLines $lines -WhatIf

        Previews receiving one line into stock.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-receive-public
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$PurchaseOrderNumber,

        [string]$RecordSource,

        [datetime]$ReceiptDate,

        [string]$Notes,

        [object[]]$ReceiveLines,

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
            $record = ConvertTo-WaspRecord -Model 'AssetReceiveTransactionModel' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'PurchaseOrderNumber', 'ReceiveLines' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['PurchaseOrderNumber'], 'Receive purchase order')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['PurchaseOrderNumber'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/ac/purchaseorder/receive-public' -Batch $batch -Parameter $PSBoundParameters
    }
}
