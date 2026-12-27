# Examples

Complete scripts are in the [Examples](../Examples) folder.

## Read

```powershell
# Two conditions. AssetCloud supports only AND
$filter = (New-WaspFilter SiteName eq 'Head Office'), (New-WaspFilter AssetPdCost gt 1000)
Get-WaspAsset -Filter $filter -SortBy AssetPdCost -Descending -First 50

# What does this person have?
Get-WaspEmployeeCheckoutStatus -EmployeeNumber 'E-100'

# History of one asset this year
Get-WaspAssetHistory -AssetTag 'LAPTOP-001' -StartDate 2026-01-01 -All

# Full export with named columns
Export-WaspAsset -Path ./assets.csv -FieldTitle ([ordered]@{ AssetTag = 'Tag'; AssetDescription = 'Description'; SiteName = 'Site' })
```

## Change

```powershell
# Change one field of an asset and keep the rest
$asset = Get-WaspAsset -Filter (New-WaspFilter AssetTag eq 'LAPTOP-001')
$asset.AssetDescription = 'Loan laptop'
$asset | Set-WaspAsset

# Move, dispose and recover
Move-WaspAsset -AssetTag 'LAPTOP-001' -ToSiteName 'Head Office' -ToLocationCode 'IT-1'
Invoke-WaspAssetDisposal -AssetTag 'LAPTOP-001' -DisposeReason 'Recycled'
Restore-WaspAsset -AssetTag 'LAPTOP-001' -RecoverReason 'Found'

# Set a custom field
Set-WaspEmployee -EmployeeNumber 'E-100' -CustomField @{ 'Badge color' = 'Blue' }
```

`Set-WaspAsset` sends the whole record. Wasp does not say what happens to fields that are left out, so read the asset first. The `Set-` commands for customers, employees, vendors and manufacturers tell AssetCloud which fields to change.

## Bulk changes

Column names must match the parameter names. Blank cells are left out; add `-IncludeEmpty` to clear those fields.

```powershell
$results = Import-Csv ./new-assets.csv | New-WaspAsset -ErrorVariable problems
$results | Where-Object { -not $_.Success } | Select-Object Name, ResultCode, Message
```

## Attachments

```powershell
Add-WaspAttachment -Path ./invoice.pdf -AssociatedTag 'LAPTOP-001' -FormType Asset
Get-WaspAttachment -AssociatedTag 'LAPTOP-001' -FormName Asset | Save-WaspAttachment -Destination ./files
```

## Stop on the first error

```powershell
try {
    Get-WaspAsset -All -ThrowOnError | Export-Csv ./assets.csv -NoTypeInformation
}
catch {
    $_.TargetObject | Format-List ErrorId, StatusCode, CorrelationId, Recommendation
    exit 1
}
```
