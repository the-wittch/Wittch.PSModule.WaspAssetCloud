function Remove-WaspAssetType {
    <#
    .SYNOPSIS
        Deletes asset types.
    .DESCRIPTION
        Calls POST public-api/asset-types/deleteassettypesbynumber.

        Needs the Delete Asset Type permission in AssetCloud. Asks for confirmation; use
        -Confirm:$false in unattended scripts.
    .PARAMETER AssetTypeNumber
        One or more asset type identifiers. Exact values only; wildcards are not expanded.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        Remove-WaspAssetType -AssetTypeNumber 'EXAMPLE-01' -WhatIf

        Shows what would be deleted without deleting it.
    .EXAMPLE
        'EXAMPLE-01', 'EXAMPLE-02' | Remove-WaspAssetType

        Deletes two records after confirming each one.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-deleteassettypesbynumber
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$AssetTypeNumber,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
    }

    process {
        foreach ($item in $AssetTypeNumber) {
            if ([string]::IsNullOrWhiteSpace($item)) { continue }
            if ($PSCmdlet.ShouldProcess($item, 'Delete asset type')) {
                Add-WaspBatchRecord -Batch $batch -Name $item.Trim() -Body $item.Trim()
            }
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/asset-types/deleteassettypesbynumber' -Batch $batch -Parameter $PSBoundParameters
    }
}
