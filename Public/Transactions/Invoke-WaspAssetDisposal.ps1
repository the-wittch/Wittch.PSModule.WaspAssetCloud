function Invoke-WaspAssetDisposal {
    <#
    .SYNOPSIS
        Disposes assets.
    .DESCRIPTION
        Calls POST public-api/transactions/dispose. Disposed fixed assets can be brought back with
        Restore-WaspAsset.

        Asks for confirmation; use -Confirm:$false in unattended scripts. Needs the Allow Dispose
        permission.
    .PARAMETER AssetTag
        One or more asset tags.
    .PARAMETER DisposeReason
        Existing dispose reason. Get-WaspDisposeReason lists them.
    .PARAMETER SiteName
        Site of the asset. Needed only for multi-quantity assets.
    .PARAMETER LocationCode
        Location of the asset. Needed only for multi-quantity assets.
    .PARAMETER GroupTag
        Group of the asset. Used only for multi-quantity assets.
    .PARAMETER Quantity
        Quantity to dispose. AssetCloud requires a value above zero for every asset. Default 1.
    .PARAMETER TransactionDate
        Date of the transaction. Defaults to now.
    .PARAMETER Note
        Note stored with the transaction.
    .PARAMETER RecordSource
        Name of the device or system making the change.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Invoke-WaspAssetDisposal -AssetTag 'LAPTOP-001' -DisposeReason 'Recycled' -WhatIf

        Previews one disposal.
    .INPUTS
        System.String, or objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-dispose
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Tag')]
        [string[]]$AssetTag,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$DisposeReason,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$SiteName,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$LocationCode,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$GroupTag,

        [Parameter(ValueFromPipelineByPropertyName)]
        [ValidateScript({ if ($_ -gt 0) { $true } else { throw 'Quantity must be greater than zero.' } })]
        [decimal]$Quantity,

        [datetime]$TransactionDate,

        [Alias('Comment')]
        [string]$Note,

        [string]$RecordSource,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
    }

    process {
        foreach ($tag in $AssetTag) {
            if ([string]::IsNullOrWhiteSpace($tag)) { continue }
            $record = [ordered]@{ AssetTag = $tag.Trim(); Quantity = [decimal]1 }
            Add-WaspOptionalValue -Record $record -Parameter $PSBoundParameters -Map @{ SiteName = 'SiteName'; LocationCode = 'LocationCode'; GroupTag = 'GroupTag'; Quantity = 'Quantity' }
            if ($PSCmdlet.ShouldProcess($record['AssetTag'], "Dispose asset with reason '$DisposeReason'")) {
                Add-WaspBatchRecord -Batch $batch -Name $record['AssetTag'] -Body $record
            }
        }
    }

    end {
        $header = [ordered]@{ DisposeReason = $DisposeReason }
        Add-WaspOptionalValue -Record $header -Parameter $PSBoundParameters -Map @{ TransactionDate = 'TransactionDate'; RecordSource = 'RecordSource'; Note = 'Note' }
        $builder = {
            param($chunk)
            $header['Assets'] = @($chunk | ForEach-Object { $_.Body })
            $header
        }
        Invoke-WaspBatch -Endpoint 'public-api/transactions/dispose' -Batch $batch -Parameter $PSBoundParameters -BodyBuilder $builder -Uncorrelated
    }
}
