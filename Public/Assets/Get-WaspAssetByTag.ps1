function Get-WaspAssetByTag {
    <#
    .SYNOPSIS
        Gets assets by exact asset tag.
    .DESCRIPTION
        Calls POST public-api/assets/getAssetsByTags once for all tags, in batches. With -Light it calls
        POST public-api/assets/getAssetsByTagsLight, which leaves out attachments and custom fields
        unless you ask for them. A tag that is not found is reported as an error; the others are still
        returned. Neither endpoint returns the location. Needs the Allow Asset permission.
    .PARAMETER Tag
        One or more asset tags.
    .PARAMETER Light
        Use the smaller response. Faster for large lookups.
    .PARAMETER IncludeAttachment
        With -Light, also return attachment information.
    .PARAMETER IncludeCustomField
        With -Light, also return custom fields.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        'LAPTOP-001', 'LAPTOP-002' | Get-WaspAssetByTag

        Looks up two assets with one request.
    .EXAMPLE
        Import-Csv .\Tags.csv | Get-WaspAssetByTag -Light -IncludeCustomField

        Looks up the AssetTag column of a CSV file.
    .INPUTS
        System.String, or objects with a Tag or AssetTag property.
    .OUTPUTS
        Wasp.Asset. The complete API record is in the Raw property.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-getAssetsByTags
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-getAssetsByTagsLight
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(DefaultParameterSetName = 'Full')]
    [OutputType('Wasp.Asset')]
    param(
        [Parameter(Position = 0, Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [Alias('AssetTag')]
        [string[]]$Tag,

        [Parameter(Mandatory, ParameterSetName = 'Light')]
        [switch]$Light,

        [Parameter(ParameterSetName = 'Light')]
        [switch]$IncludeAttachment,

        [Parameter(ParameterSetName = 'Light')]
        [switch]$IncludeCustomField,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $tags = New-Object System.Collections.Generic.List[string]
    }

    process {
        foreach ($item in $Tag) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $tags.Add($item.Trim()) }
        }
    }

    end {
        if ($tags.Count -eq 0) {
            throw 'At least one non-empty Tag is required.'
        }
        $lookup = @{ Endpoint = 'public-api/assets/getAssetsByTags' }
        if ($Light) {
            $lookup['Endpoint'] = 'public-api/assets/getAssetsByTagsLight'
            $lookup['BodyBuilder'] = {
                param($chunk)
                @{ AssetTags = $chunk; ContainsAttachments = [bool]$IncludeAttachment; ContainsCustomFields = [bool]$IncludeCustomField }
            }
        }
        $rows = Invoke-WaspKeyLookup @lookup -Key $tags.ToArray() -Parameter $PSBoundParameters
        if ($Raw) { return $rows }
        $rows | Format-WaspAssetInfo
    }
}
