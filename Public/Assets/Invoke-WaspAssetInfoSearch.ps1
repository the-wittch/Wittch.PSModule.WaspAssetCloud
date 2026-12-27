function Invoke-WaspAssetInfoSearch {
    <#
    .SYNOPSIS
        Finds assets by tag, serial number or description (version 1 output).
    .DESCRIPTION
        Calls POST public-api/assets/assetinfosearch and returns the simplified objects of version 1.
        New scripts should use Find-WaspAsset, which returns the documented field names. Returns at
        most 500 records. Needs the Allow Asset permission.
    .PARAMETER SearchPattern
        Text to look for in the asset tag, serial number or description.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Invoke-WaspAssetInfoSearch -SearchPattern 'LAPTOP-001'

        Lists matching assets.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Asset
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-assetinfosearch
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding()]
    [OutputType('Wasp.Asset')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [Alias('AssetTag')]
        [string]$SearchPattern,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
    }

    process {
        $rows = Invoke-WaspTextSearch -Endpoint 'public-api/assets/assetinfosearch' -Body @{ SearchPattern = $SearchPattern } -Parameter $PSBoundParameters -Context $context
        if ($Raw) { return $rows }
        $rows | Format-WaspAssetInfo
    }
}
