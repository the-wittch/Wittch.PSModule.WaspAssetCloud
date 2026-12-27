function Find-WaspAsset {
    <#
    .SYNOPSIS
        Finds assets by tag, serial number or description.
    .DESCRIPTION
        Calls POST public-api/assets/assetinfosearch.

        Returns at most 500 records and includes inactive assets (see AssetRecordStatus). Site,
        location and check-out values are not filled in; use Get-WaspAsset -Filter for those. Needs
        the Allow Asset permission.
    .PARAMETER SearchPattern
        Text to look for anywhere in the searched fields. Wildcards are not used.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Find-WaspAsset -SearchPattern 'Dell'

        Lists the records that contain the text.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.AssetInfo
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-assetinfosearch
    #>
    [CmdletBinding()]
    [OutputType('Wasp.AssetInfo')]
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]$SearchPattern,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $context = Get-WaspContext
    }

    process {
        Invoke-WaspTextSearch -Endpoint 'public-api/assets/assetinfosearch' -Body @{ SearchPattern = $SearchPattern } -Parameter $PSBoundParameters -Context $context -TypeName 'Wasp.AssetInfo' -Cap 500
    }
}
