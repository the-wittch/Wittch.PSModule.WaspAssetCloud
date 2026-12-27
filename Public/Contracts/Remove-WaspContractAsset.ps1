function Remove-WaspContractAsset {
    <#
    .SYNOPSIS
        Removes assets from an existing contract.
    .DESCRIPTION
        Calls POST public-api/contracts/removeAssets.

        Removes the link only; the asset itself is not changed. If one asset fails, the others are
        still removed.

        Needs the Edit Contract permission in AssetCloud.
    .PARAMETER ContractNumber
        The contract to change.
    .PARAMETER AssetTag
        One or more assets to remove.
    .PARAMETER BatchSize
        Contracts per request (1-500). The documented limit counts contracts, not assets.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        'EXAMPLE-01', 'EXAMPLE-02' | Remove-WaspContractAsset -ContractNumber 'EXAMPLE' -WhatIf

        Shows the change for two assets without making it.
    .EXAMPLE
        Import-Csv .\Links.csv | Remove-WaspContractAsset

        Uses the ContractNumber and AssetTag columns of a CSV file. Rows for the same contract are
        combined into one entry.
    .INPUTS
        System.String, or objects with ContractNumber and AssetTag properties.
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-removeAssets
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]$ContractNumber,

        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$AssetTag,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $links = New-Object System.Collections.Specialized.OrderedDictionary ([System.StringComparer]::OrdinalIgnoreCase)
    }

    process {
        foreach ($item in $AssetTag) {
            if ([string]::IsNullOrWhiteSpace($item)) { continue }
            if ($PSCmdlet.ShouldProcess("contract '$ContractNumber'", "Remove asset '$($item.Trim())'")) {
                if (-not $links.Contains($ContractNumber.Trim())) {
                    $links[$ContractNumber.Trim()] = New-Object System.Collections.Generic.List[string]
                }
                $links[$ContractNumber.Trim()].Add($item.Trim())
            }
        }
    }

    end {
        $batch = New-WaspBatch
        foreach ($name in $links.Keys) {
            Add-WaspBatchRecord -Batch $batch -Name $name -Body $links[$name].ToArray()
        }
        Invoke-WaspBatch -Endpoint 'public-api/contracts/removeAssets' -Batch $batch -Parameter $PSBoundParameters -Shape Dictionary -Uncorrelated
    }
}
