function Get-WaspAssetHistory {
    <#
    .SYNOPSIS
        Gets the transaction history of an asset, newest first.
    .DESCRIPTION
        Calls POST public-api/transactions/asset/history. Needs the Allow Transaction History permission.

        Without -All or -First, one page is returned and a warning tells you if there is more.
    .PARAMETER AssetTag
        Asset tag.
    .PARAMETER StartDate
        Leave out older transactions.
    .PARAMETER EndDate
        Leave out newer transactions.
    .PARAMETER All
        Return the complete history, fetching pages as needed.
    .PARAMETER First
        Return at most this many transactions per asset.
    .PARAMETER Page
        Page to start from. The first page is 1.
    .PARAMETER PageSize
        Transactions per request (1-500). Defaults to the configured PageSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspAssetHistory -AssetTag 'LAPTOP-001' -All

        Returns the complete history of one asset.
    .EXAMPLE
        'LAPTOP-001', 'LAPTOP-002' | Get-WaspAssetHistory -StartDate 2026-01-01 -First 20

        Returns up to 20 transactions since a date for each asset.
    .INPUTS
        System.String, or objects with an AssetTag property.
    .OUTPUTS
        Wasp.AssetTransaction
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-asset-history
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding()]
    [OutputType('Wasp.AssetTransaction')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Tag')]
        [string]$AssetTag,

        [datetime]$StartDate,

        [datetime]$EndDate,

        [switch]$All,

        [ValidateRange(1, 2147483647)]
        [int]$First,

        [ValidateRange(1, 2147483647)]
        [int]$Page,

        [ValidateRange(1, 500)]
        [int]$PageSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    process {
        $body = [ordered]@{ AssetTag = $AssetTag.Trim() }
        if ($PSBoundParameters.ContainsKey('StartDate')) { $body['StartDate'] = $StartDate }
        if ($PSBoundParameters.ContainsKey('EndDate')) { $body['EndDate'] = $EndDate }
        Invoke-WaspPagedQuery -Endpoint 'public-api/transactions/asset/history' -Parameter $PSBoundParameters -TypeName 'Wasp.AssetTransaction' -SimpleBody $body
    }
}
