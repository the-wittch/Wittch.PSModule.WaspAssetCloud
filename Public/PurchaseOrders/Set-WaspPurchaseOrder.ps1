function Set-WaspPurchaseOrder {
    <#
    .SYNOPSIS
        Updates purchase orders by sending the full record.
    .DESCRIPTION
        Calls POST public-api/ac/purchaseorder/update.

        The documentation does not say that omitted fields keep their current value. Retrieve the
        record, change it, and send the whole record back rather than sending only the changed
        fields.

        Needs the Edit Purchase Order permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER PurchaseOrderNumber
        Unique purchase order number. Required, here or in the input object.
    .PARAMETER DescriptionText
        Description of the order.
    .PARAMETER ReferenceNumber
        Reference number of the order.
    .PARAMETER DateStarted
        Start date of the order.
    .PARAMETER DateDue
        Due date of the order.
    .PARAMETER VendorNumber
        Vendor number.
    .PARAMETER OrderStatus
        Order status. Documented status and reason pairs: Draft-OK, Open-PoOpenIssued,
        Closed-ReceiverCancel, Closed-VendorCancel.
    .PARAMETER OrderStatusReasonCode
        Reason code that goes with the order status.
    .PARAMETER ShipMethod
        Shipping method.
    .PARAMETER PayMethod
        Payment method.
    .PARAMETER ShippingCost
        Shipping cost.
    .PARAMETER TaxCost
        Tax cost.
    .PARAMETER TotalCost
        Total cost.
    .PARAMETER ShipToContact
        Shipping address: an object or hashtable with AddressLine1, AddressCity and the other
        documented address fields.
    .PARAMETER VendorContact
        Vendor address: an object or hashtable with AddressLine1, AddressCity and the other
        documented address fields.
    .PARAMETER PurchaseOrderLines
        Order lines: objects or hashtables with AssetTag, QuantityRequested, AssetPrice and the
        other documented line fields. Only multi-quantity assets can be ordered.
    .PARAMETER PurchaseOrderNotes
        Notes: objects or hashtables with NoteText and NoteDate.
    .PARAMETER Quantity
        Quantity.
    .PARAMETER SiteName
        Site name.
    .PARAMETER PurchaseDate
        Purchase date.
    .PARAMETER PurchaseCost
        Purchase cost.
    .PARAMETER CustomField
        Custom field values as a hashtable: @{ 'Label' = value }. Text, number and date values go to
        the matching custom field slot.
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
        Import-Csv .\Records.csv | Set-WaspPurchaseOrder -WhatIf

        Shows what would be sent for each CSV row without changing anything.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-update
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$PurchaseOrderNumber,

        [string]$DescriptionText,

        [string]$ReferenceNumber,

        [datetime]$DateStarted,

        [datetime]$DateDue,

        [string]$VendorNumber,

        [string]$OrderStatus,

        [string]$OrderStatusReasonCode,

        [string]$ShipMethod,

        [string]$PayMethod,

        [decimal]$ShippingCost,

        [decimal]$TaxCost,

        [decimal]$TotalCost,

        [object]$ShipToContact,

        [object]$VendorContact,

        [object[]]$PurchaseOrderLines,

        [object[]]$PurchaseOrderNotes,

        [decimal]$Quantity,

        [string]$SiteName,

        [datetime]$PurchaseDate,

        [decimal]$PurchaseCost,

        [Alias('CustomFields')]
        [System.Collections.IDictionary]$CustomField,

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
            $record = ConvertTo-WaspRecord -Model 'AssetPurchaseOrderInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'PurchaseOrderNumber' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['PurchaseOrderNumber'], 'Update purchase order')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['PurchaseOrderNumber'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/ac/purchaseorder/update' -Batch $batch -Parameter $PSBoundParameters
    }
}
