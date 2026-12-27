function Set-WaspPurchaseOrderStatus {
    <#
    .SYNOPSIS
        Changes the status of purchase orders.
    .DESCRIPTION
        Calls POST public-api/ac/purchaseorder/updateorderstatusbynumber.

        Documented status and reason code combinations: Draft with OK, Open with PoOpenIssued,
        Closed with ReceiverCancel, Closed with VendorCancel.

        Needs the Edit Purchase Order permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER PurchaseOrderNumber
        It is the unique order number for the purchase order. Required, here or in the input object.
    .PARAMETER OrderStatusCode
        Indicates the order status code. Required, here or in the input object.
    .PARAMETER OrderStatusReasonCode
        Indicates the order status reason code. Required, here or in the input object.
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
        Set-WaspPurchaseOrderStatus -PurchaseOrderNumber 'PO-1001' -OrderStatusCode Open -OrderStatusReasonCode PoOpenIssued -WhatIf

        Previews issuing an order.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-updateorderstatusbynumber
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$PurchaseOrderNumber,

        [string]$OrderStatusCode,

        [string]$OrderStatusReasonCode,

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
            $record = ConvertTo-WaspRecord -Model 'PurchaseOrderStatusParameters' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'PurchaseOrderNumber', 'OrderStatusCode', 'OrderStatusReasonCode' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['PurchaseOrderNumber'], 'Change purchase order status')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['PurchaseOrderNumber'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/ac/purchaseorder/updateorderstatusbynumber' -Batch $batch -Parameter $PSBoundParameters
    }
}
