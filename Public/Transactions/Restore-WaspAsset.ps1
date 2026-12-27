function Restore-WaspAsset {
    <#
    .SYNOPSIS
        Recovers disposed fixed assets.
    .DESCRIPTION
        Calls POST public-api/transactions/recover. Assets that are not found or already active are
        reported and skipped; the others are recovered.

        Needs the Allow Recover permission.
    .PARAMETER AssetTag
        One or more asset tags.
    .PARAMETER RecoverReason
        Existing recover reason. Get-WaspRecoverReason lists them.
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
        Restore-WaspAsset -AssetTag 'LAPTOP-001' -RecoverReason 'Found' -WhatIf

        Previews one recovery.
    .INPUTS
        System.String, or objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-recover
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Tag')]
        [string[]]$AssetTag,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$RecoverReason,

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
            if ($PSCmdlet.ShouldProcess($tag.Trim(), "Recover asset with reason '$RecoverReason'")) {
                Add-WaspBatchRecord -Batch $batch -Name $tag.Trim() -Body $tag.Trim()
            }
        }
    }

    end {
        $header = [ordered]@{ RecoverReason = $RecoverReason }
        Add-WaspOptionalValue -Record $header -Parameter $PSBoundParameters -Map @{ TransactionDate = 'TransactionDate'; RecordSource = 'RecordSource'; Note = 'Note' }
        $builder = {
            param($chunk)
            $header['AssetTags'] = @($chunk | ForEach-Object { $_.Body })
            $header
        }
        Invoke-WaspBatch -Endpoint 'public-api/transactions/recover' -Batch $batch -Parameter $PSBoundParameters -BodyBuilder $builder -Uncorrelated
    }
}
