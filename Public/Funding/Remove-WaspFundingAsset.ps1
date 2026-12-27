function Remove-WaspFundingAsset {
    <#
    .SYNOPSIS
        Removes assets from an existing funding.
    .DESCRIPTION
        Calls POST public-api/funding/removeFundingAssets.

        Removes the link only; the asset itself is not changed.

        Needs the Edit Funding permission in AssetCloud.
    .PARAMETER FundingName
        The funding to change.
    .PARAMETER AssetTag
        One or more assets to remove.
    .PARAMETER BatchSize
        Fundings per request (1-500). The documented limit counts fundings, not assets.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        'EXAMPLE-01', 'EXAMPLE-02' | Remove-WaspFundingAsset -FundingName 'EXAMPLE' -WhatIf

        Shows the change for two assets without making it.
    .EXAMPLE
        Import-Csv .\Links.csv | Remove-WaspFundingAsset

        Uses the FundingName and AssetTag columns of a CSV file. Rows for the same funding are
        combined into one entry.
    .INPUTS
        System.String, or objects with FundingName and AssetTag properties.
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-removeFundingAssets
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]$FundingName,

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
            if ($PSCmdlet.ShouldProcess("funding '$FundingName'", "Remove asset '$($item.Trim())'")) {
                if (-not $links.Contains($FundingName.Trim())) {
                    $links[$FundingName.Trim()] = New-Object System.Collections.Generic.List[string]
                }
                $links[$FundingName.Trim()].Add($item.Trim())
            }
        }
    }

    end {
        $batch = New-WaspBatch
        foreach ($name in $links.Keys) {
            Add-WaspBatchRecord -Batch $batch -Name $name -Body $links[$name].ToArray()
        }
        Invoke-WaspBatch -Endpoint 'public-api/funding/removeFundingAssets' -Batch $batch -Parameter $PSBoundParameters -Shape Dictionary -Uncorrelated
    }
}
