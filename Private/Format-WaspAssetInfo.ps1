function Format-WaspAssetInfo {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [object]$Item
    )

    process {
        $customFieldHash = @{}
        foreach ($field in @($Item.CustomFields)) {
            if ($null -ne $field -and $field.DcfLabel) {
                $customFieldHash[[string]$field.DcfLabel] = $field.DcfTextValue
            }
        }

        [pscustomobject]@{
            PSTypeName       = 'Wasp.Asset'
            AssetTag         = $Item.AssetTag
            AssetDescription = $Item.AssetDescription
            SerialNumber     = $Item.AssetSerialNumber
            Manufacturer     = $Item.ManufacturerName
            Model            = $Item.AssetModelName
            AssetType        = $Item.AssetTypeNumber
            Condition        = $Item.ConditionDescription
            SiteName         = $Item.SiteName
            LocationCode     = $Item.LocationCode
            OwnerName        = $Item.OwnerName
            OwnerNumber      = $Item.OwnerNumber
            HasAttachment    = $Item.HasAttachment
            AssetStatus      = $customFieldHash['Asset Status']
            CustomFields     = $customFieldHash
            Raw              = $Item
        }
    }
}
