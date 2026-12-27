function Remove-WaspPurchaseOrder {
    <#
    .SYNOPSIS
        Deletes purchase orders.
    .DESCRIPTION
        Calls POST public-api/ac/purchaseorder/deleteordersbynumber.

        Only orders in Draft status can be deleted.

        Needs the Delete Purchase Order permission in AssetCloud. Asks for confirmation; use
        -Confirm:$false in unattended scripts.
    .PARAMETER PurchaseOrderNumber
        One or more purchase order identifiers. Exact values only; wildcards are not expanded.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        Remove-WaspPurchaseOrder -PurchaseOrderNumber 'EXAMPLE-01' -WhatIf

        Shows what would be deleted without deleting it.
    .EXAMPLE
        'EXAMPLE-01', 'EXAMPLE-02' | Remove-WaspPurchaseOrder

        Deletes two records after confirming each one.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-deleteordersbynumber
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$PurchaseOrderNumber,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
    }

    process {
        foreach ($item in $PurchaseOrderNumber) {
            if ([string]::IsNullOrWhiteSpace($item)) { continue }
            if ($PSCmdlet.ShouldProcess($item, 'Delete purchase order')) {
                Add-WaspBatchRecord -Batch $batch -Name $item.Trim() -Body $item.Trim()
            }
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/ac/purchaseorder/deleteordersbynumber' -Batch $batch -Parameter $PSBoundParameters
    }
}
