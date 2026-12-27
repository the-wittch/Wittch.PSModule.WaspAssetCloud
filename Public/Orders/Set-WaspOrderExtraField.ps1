function Set-WaspOrderExtraField {
    <#
    .SYNOPSIS
        Updates header fields of an existing order.
    .DESCRIPTION
        Calls PUT public-api/ic/order/SaveOrderExtraFields, which Wasp lists in the AssetCloud API
        documentation. Only the fields you supply are changed. The accepted order type names are not
        documented, and order lines are honored only for purchase orders.
    .PARAMETER OrderNumber
        Number of the order to change.
    .PARAMETER OrderType
        Type of the order. Together with the number it identifies the order.
    .PARAMETER NewOrderNumber
        Rename the order.
    .PARAMETER AttachmentPath
        File to attach. A file with the same name on this order is replaced.
    .PARAMETER OrderLinesToUpdate
        Lines with a new requested quantity: objects or hashtables with ItemNumber and RequestedQuantity.
    .PARAMETER OrderPriority
        Priority from 0 (lowest or unspecified) to 10 (highest).
    .PARAMETER OrderSourceText
        Name of the system that produced the order, up to 100 characters.
    .PARAMETER SiteName
        Default site of the order. An empty string removes the current value.
    .PARAMETER LocationCode
        Default location of the order.
    .PARAMETER OrderReferenceNumber
        Reference number.
    .PARAMETER OrderAltReference
        Alternative reference.
    .PARAMETER DateStarted
        Start date.
    .PARAMETER OrderDueDate
        Due date.
    .PARAMETER OrderDateCompleted
        Completion date.
    .PARAMETER OrderSupplier
        Supplier of the order.
    .PARAMETER OrderDescriptionText
        Description of the order.
    .PARAMETER Requestor
        Person who requested the order.
    .PARAMETER IsDropShip
        Whether the order is a drop shipment.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Set-WaspOrderExtraField -OrderNumber 'PO-1001' -OrderType 'PurchaseOrder' -OrderPriority 5 -WhatIf

        Previews a priority change. Check the order type name with Wasp; it is not documented.
    .INPUTS
        None
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=PUT-public-api-ic-order-SaveOrderExtraFields
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$OrderNumber,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$OrderType,

        [ValidateNotNullOrEmpty()]
        [string]$NewOrderNumber,

        [ValidateNotNullOrEmpty()]
        [string]$AttachmentPath,

        [object[]]$OrderLinesToUpdate,

        [ValidateRange(0, 10)]
        [int]$OrderPriority,

        [ValidateLength(1, 100)]
        [string]$OrderSourceText,

        [AllowEmptyString()]
        [string]$SiteName,

        [AllowEmptyString()]
        [string]$LocationCode,

        [string]$OrderReferenceNumber,

        [string]$OrderAltReference,

        [datetime]$DateStarted,

        [datetime]$OrderDueDate,

        [datetime]$OrderDateCompleted,

        [string]$OrderSupplier,

        [string]$OrderDescriptionText,

        [string]$Requestor,

        [bool]$IsDropShip,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    $body = ConvertTo-WaspRecord -Model 'SaveOrderExtraFieldsRequestModel' -Parameter $PSBoundParameters -Required 'OrderNumber', 'OrderType'
    $file = $null
    if ($AttachmentPath) {
        $file = Get-Item -LiteralPath (Resolve-WaspFilePath -Path $AttachmentPath) -ErrorAction Stop
        $body['AttachmentFileName'] = $file.Name
    }
    if ($body.Count -le 2) { throw 'There is nothing to update.' }
    if (-not $PSCmdlet.ShouldProcess("$OrderType '$OrderNumber'", 'Update order')) { return }
    if ($file) { $body['AttachmentData'] = [System.IO.File]::ReadAllBytes($file.FullName) }

    $response = Invoke-WaspApi -Endpoint 'public-api/ic/order/SaveOrderExtraFields' -Method PUT -Body $body -SkipEnvelopeError -ThrowOnError:$ThrowOnError
    if ($null -eq $response) { return }
    if ($Raw) { $response }
    Write-WaspBatchResult -Response $response -Record @([pscustomobject]@{ Name = $OrderNumber; Body = $null }) -Operation 'PUT public-api/ic/order/SaveOrderExtraFields' -Quiet:$Raw -ThrowOnError:$ThrowOnError
}
