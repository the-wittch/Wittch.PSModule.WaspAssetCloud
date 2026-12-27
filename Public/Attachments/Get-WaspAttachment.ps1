function Get-WaspAttachment {
    <#
    .SYNOPSIS
        Lists the attachments of assets, employees, contracts and other records.
    .DESCRIPTION
        Calls POST public-api/attachments/getAttachmentmetadataByAssociatedTag once per tag. The result
        describes the files; pipe it to Save-WaspAttachment to download them.

        Needs the Edit permission of the form, even though nothing is changed.
    .PARAMETER AssociatedTag
        Identifier of the record, such as an asset tag or employee number.
    .PARAMETER FormName
        Kind of record. The documentation does not list the accepted names. Asset, AssetType,
        Employee, Customer, Contract and AssetFunding are the names in its list of form types.
    .PARAMETER IncludeContent
        Also return the file content, using one POST public-api/attachments/getAttachmentsByAssociatedTagsList
        request for all tags. This can use a lot of memory; Save-WaspAttachment does not.
    .PARAMETER Legacy
        Use the obsolete getAttachmentsByAssociatedTag endpoint, which also returns the content.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspAttachment -AssociatedTag 'LAPTOP-001' -FormName Asset

        Lists the files attached to one asset.
    .EXAMPLE
        Get-WaspAttachment -AssociatedTag 'LAPTOP-001' -FormName Asset | Save-WaspAttachment -Destination .\Files

        Downloads the files attached to one asset.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Attachment
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-getAttachmentmetadataByAssociatedTag
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-getAttachmentsByAssociatedTagsList
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-getAttachmentsByAssociatedTag
    #>
    [CmdletBinding(DefaultParameterSetName = 'Metadata')]
    [OutputType('Wasp.Attachment')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('AssetTag')]
        [string[]]$AssociatedTag,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$FormName,

        [Parameter(Mandatory, ParameterSetName = 'Content')]
        [switch]$IncludeContent,

        [Parameter(Mandatory, ParameterSetName = 'Legacy')]
        [switch]$Legacy,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $tags = New-Object System.Collections.Generic.List[string]
        $context = Get-WaspContext
        $emit = {
            param($Row, $Tag)
            Add-Member -InputObject $Row -NotePropertyName AssociatedTag -NotePropertyValue $Tag -Force
            Add-WaspTypeName -InputObject $Row -TypeName 'Wasp.Attachment'
        }
    }

    process {
        foreach ($item in $AssociatedTag) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $tags.Add($item.Trim()) }
        }
    }

    end {
        if ($tags.Count -eq 0) { return }
        if ($IncludeContent) {
            $body = @{ AssociatedTags = $tags.ToArray(); FormName = $FormName }
            $response = Invoke-WaspApi -Endpoint 'public-api/attachments/getAttachmentsByAssociatedTagsList' -Method POST -Body $body -ReadOnly -Context $context -ThrowOnError:$ThrowOnError
            if ($null -eq $response) { return }
            if ($Raw) { return $response }
            if ($response.Data) {
                foreach ($entry in $response.Data.PSObject.Properties) {
                    foreach ($row in @($entry.Value)) { if ($row) { & $emit $row $entry.Name } }
                }
            }
            return
        }

        $endpoint = if ($Legacy) { 'public-api/attachments/getAttachmentsByAssociatedTag' } else { 'public-api/attachments/getAttachmentmetadataByAssociatedTag' }
        foreach ($tag in $tags) {
            $response = Invoke-WaspApi -Endpoint $endpoint -Method POST -Body @{ AssociatedTag = $tag; FormName = $FormName } -ReadOnly -Context $context -ThrowOnError:$ThrowOnError
            if ($null -eq $response) { return }
            if ($Raw) { $response; continue }
            foreach ($row in @(Get-WaspResponseData -Response $response)) { & $emit $row $tag }
        }
    }
}
