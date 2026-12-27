# One entry per documented operation: the command to run and the body it must send.
# Path is only given when the route contains a value.
$paged = @{ IgnoreAttachments = $true; IgnoreGeoLocation = $true; PageSize = 100; PageNumber = 1 }
$export = @{
    IgnoreAttachments = $true; IgnoreGeoLocation = $true
    FieldTitles = @(@{ Key = 'AssetTag'; Value = 'Tag' }, @{ Key = 'SiteName'; Value = 'Site' })
    Sort = @(@{ Field = 'AssetTag'; Dir = 'asc' }); Filter = @{ field = 'SiteName'; operator = 'eq'; value = 'Head Office' }
    DateOnlyFields = @('AssetPdPurchaseDate'); ExportDateFormat = 'yyyy-MM-dd'
}
$exportParameters = @{
    FieldTitle = [ordered]@{ AssetTag = 'Tag'; SiteName = 'Site' }; SortBy = 'AssetTag'; Filter = @{ Field = 'SiteName'; Value = 'Head Office' }
    DateOnlyField = 'AssetPdPurchaseDate'; DateFormat = 'yyyy-MM-dd'
}
$day = [datetime]::SpecifyKind([datetime]'2026-01-31', 'Utc')

@{
    'POST-public-api-addresses-customer-obsoletesave' = @{ Run = { Set-WaspCustomerAddress -CustomerNumber C1 -AddressTypeName Work -AddressCity Springfield -Legacy }; Body = @(@{ CustomerNumber = 'C1'; CustomerNo = 'C1'; AddressTypeName = 'Work'; AddressCity = 'Springfield' }) }
    'POST-public-api-addresses-employee-obsoletesave' = @{ Run = { Set-WaspEmployeeAddress -EmployeeNumber E1 -AddressTypeName Work -AddressCity Springfield -Legacy }; Body = @(@{ EmployeeNumber = 'E1'; AddressTypeName = 'Work'; AddressCity = 'Springfield' }) }
    'POST-public-api-addresses-customer-save' = @{ Run = { Set-WaspCustomerAddress -CustomerNumber C1 -AddressTypeName Work -AddressLine1 'Main 1' }; Body = @(@{ CustomerNumber = 'C1'; CustomerNo = 'C1'; AddressTypeName = 'Work'; AddressLine1 = 'Main 1' }) }
    'POST-public-api-addresses-employee-save' = @{ Run = { Set-WaspEmployeeAddress -EmployeeNumber E1 -AddressTypeName Work -AddressLine1 'Main 1' }; Body = @(@{ EmployeeNumber = 'E1'; AddressTypeName = 'Work'; AddressLine1 = 'Main 1' }) }
    'POST-public-api-addresses-manufacturers-save' = @{ Run = { Set-WaspManufacturerAddress -ManufacturerName Contoso -AddressTypeName Work -AddressLine1 'Main 1' }; Body = @(@{ ManufacturerName = 'Contoso'; AddressTypeName = 'Work'; AddressLine1 = 'Main 1' }) }
    'POST-public-api-addresses-supplier-save' = @{ Run = { Set-WaspVendorAddress -VendorNumber V1 -AddressTypeName Work -AddressLine1 'Main 1' }; Body = @(@{ VendorNumber = 'V1'; AddressTypeName = 'Work'; AddressLine1 = 'Main 1' }) }

    'POST-public-api-ac-purchaseorder-create' = @{ Run = { New-WaspPurchaseOrder -PurchaseOrderNumber PO1 -VendorNumber V1 -DateDue $day }; Body = @(@{ PurchaseOrderNumber = 'PO1'; VendorNumber = 'V1'; DateDue = $day }) }
    'POST-public-api-ac-purchaseorder-update' = @{ Run = { Set-WaspPurchaseOrder -PurchaseOrderNumber PO1 -TotalCost 12.5 }; Body = @(@{ PurchaseOrderNumber = 'PO1'; TotalCost = 12.5 }) }
    'POST-public-api-ac-purchaseorder-advancedinfosearch' = @{ Run = { Get-WaspPurchaseOrder -Legacy }; Body = $paged }
    'POST-public-api-ac-purchaseorder-purchaseordersearch' = @{ Run = { Get-WaspPurchaseOrder }; Body = $paged }
    'POST-public-api-ac-purchaseorder-getordersbynumber' = @{ Run = { Get-WaspPurchaseOrder -PurchaseOrderNumber PO1 }; Body = @('PO1') }
    'POST-public-api-ac-purchaseorder-deleteordersbynumber' = @{ Run = { Remove-WaspPurchaseOrder -PurchaseOrderNumber PO1 }; Body = @('PO1') }
    'POST-public-api-ac-purchaseorder-updateorderstatusbynumber' = @{ Run = { Set-WaspPurchaseOrderStatus -PurchaseOrderNumber PO1 -OrderStatusCode S -OrderStatusReasonCode R }; Body = @(@{ PurchaseOrderNumber = 'PO1'; OrderStatusCode = 'S'; OrderStatusReasonCode = 'R' }) }
    'POST-public-api-ac-purchaseorder-receive-public' = @{ Run = { Receive-WaspPurchaseOrder -PurchaseOrderNumber PO1 -Notes ok -ReceiveLines @{ Quantity = 2 } }; Body = @(@{ PurchaseOrderNumber = 'PO1'; Notes = 'ok'; ReceiveLines = @(@{ Quantity = 2 }) }) }

    'POST-public-api-assets-createFixedAssets' = @{ Run = { New-WaspAsset -AssetTag T1 -AssetTypeNumber LAP -SiteName HQ -LocationCode IT }; Body = @(@{ AssetTag = 'T1'; AssetTypeNumber = 'LAP'; SiteName = 'HQ'; LocationCode = 'IT'; AssetTransQuantity = 1 }) }
    'POST-public-api-assets-updateFixedAssets' = @{ Run = { Set-WaspAsset -AssetTag T1 -AssetDescription New }; Body = @(@{ AssetTag = 'T1'; AssetDescription = 'New' }) }
    'POST-public-api-assets-UpdateSpecificFieldsOfFixedAssets' = @{ Run = { Update-WaspAssetField -InputObject @{ AssetTag = 'T1'; AssetDescription = 'New' } }; Body = @(@{ AssetTag = 'T1'; AssetDescription = 'New' }) }
    'POST-public-api-assets-createMultiQuantityAssets' = @{ Run = { New-WaspMultiQuantityAsset -AssetTag M1 -AssetTypeNumber CBL -AssetDefaultCost 4 }; Body = @(@{ AssetTag = 'M1'; AssetTypeNumber = 'CBL'; AssetDefaultCost = 4 }) }
    'POST-public-api-assets-updateMultiQuantityAssets' = @{ Run = { Set-WaspMultiQuantityAsset -AssetTag M1 -AssetTypeDescription Cable }; Body = @(@{ AssetTag = 'M1'; AssetTypeDescription = 'Cable' }) }
    'POST-public-api-assets-AddAssetQuantity' = @{ Run = { Add-WaspAssetQuantity -AssetTag M1 -SiteName HQ -LocationCode IT -AssetTransQuantity 5 }; Body = @(@{ AssetTag = 'M1'; SiteName = 'HQ'; LocationCode = 'IT'; AssetTransQuantity = 5 }) }
    'POST-public-api-assets-getAssetsByTags' = @{ Run = { 'T1', 'T2' | Get-WaspAssetByTag }; Body = @('T1', 'T2') }
    'POST-public-api-assets-getAssetsByTagsLight' = @{ Run = { Get-WaspAssetByTag -Tag T1 -Light -IncludeCustomField }; Body = @{ AssetTags = @('T1'); ContainsAttachments = $false; ContainsCustomFields = $true } }
    'POST-public-api-assets-assetinfosearch' = @{ Run = { Find-WaspAsset -SearchPattern Dell }; Body = @{ SearchPattern = 'Dell' } }
    'POST-public-api-assets-assetadvancedinfosearch' = @{ Run = { Get-WaspAsset -Filter (New-WaspFilter SiteName eq HQ), (New-WaspFilter AssetPdCost gt 10) -SortBy AssetTag -Descending -FilterTimeZone 'Eastern Standard Time' -WorkingSiteId 3, 4 -PageSize 50 -Page 2 }; Body = @{ IgnoreAttachments = $true; IgnoreGeoLocation = $true; PageSize = 50; PageNumber = 2; Sort = @(@{ Field = 'AssetTag'; Dir = 'desc' }); Filter = @{ logic = 'and'; filters = @(@{ field = 'SiteName'; operator = 'eq'; value = 'HQ' }, @{ field = 'AssetPdCost'; operator = 'gt'; value = 10 }) }; ClientUtcOffset = @{ Id = 'Eastern Standard Time' }; WorkingSiteIdCsvList = '3,4' } }
    'GET-public-api-assets-checkout-status-AssetTag' = @{ Run = { Get-WaspAssetCheckoutStatus -AssetTag 'T/1 a' }; Path = 'public-api/assets/checkout-status/T%2F1%20a' }
    'POST-public-api-assets-saveLdapModelsByAssetSerialNumber' = @{ Run = { Sync-WaspAsset -InputObject @{ AssetSerialNumber = 'S1' } }; Body = @(@{ AssetSerialNumber = 'S1' }) }
    'POST-public-api-assets-streamgridrequestcsvflat' = @{ Run = { Export-WaspAsset -Path $csv -View Flat @exportParameters }; Body = $export; Csv = $true }
    'POST-public-api-assets-streamgridrequestcsvunique' = @{ Run = { Export-WaspAsset -Path $csv @exportParameters }; Body = $export; Csv = $true }
    'POST-public-api-assets-streamgridrequestcsvmqa' = @{ Run = { Export-WaspAsset -Path $csv -View MultiQuantity @exportParameters }; Body = $export; Csv = $true }

    'POST-public-api-asset-types-create' = @{ Run = { New-WaspAssetType -AssetTypeNumber LAP -AssetTypeDescription Laptop -AssetDefaultCost 900 }; Body = @(@{ AssetTypeNumber = 'LAP'; AssetTypeDescription = 'Laptop'; AssetDefaultCost = 900 }) }
    'POST-public-api-asset-types-update' = @{ Run = { Set-WaspAssetType -AssetTypeNumber LAP -AssetTypeDescription Laptop }; Body = @(@{ AssetTypeNumber = 'LAP'; AssetTypeDescription = 'Laptop' }) }
    'POST-public-api-asset-types-getassettypesbynumber' = @{ Run = { Get-WaspAssetType -AssetTypeNumber LAP }; Body = @('LAP') }
    'POST-public-api-asset-types-infosearch' = @{ Run = { Find-WaspAssetType -SearchPattern LAP -AssetClass InventoryAsset }; Body = @{ SearchPattern = 'LAP'; AssetClass = 2 } }
    'POST-public-api-asset-types-advancedinfosearch' = @{ Run = { Get-WaspAssetType }; Body = $paged }
    'POST-public-api-asset-types-deleteassettypesbynumber' = @{ Run = { Remove-WaspAssetType -AssetTypeNumber LAP }; Body = @('LAP') }
    'POST-public-api-asset-types-simple-all' = @{ Run = { Get-WaspAssetType -Simple } }

    'POST-public-api-attachments-uplodAttachmentsForForms' = @{ Run = { Add-WaspAttachment -Path $png -AssociatedTag T1 -FormType Asset -SetDefault }; Body = @{ AttachmentsList = @(@{ AttachmentFileByteArray = 'AQID'; AttachmentType = 2; AttachmentFileName = 'photo.png'; IsDefaultAttachment = $true }); AttachmentFormType = 200; AssociatedObjectList = @('T1') } }
    'POST-public-api-attachments-uplodBatchAttachmentsForForms' = @{ Run = { 'E1', 'E2' | ForEach-Object { [pscustomobject]@{ Path = $png; AssociatedTag = $_ } } | Add-WaspAttachment -FormType Employee -AttachmentType Signature }; Body = @('E1', 'E2' | ForEach-Object { @{ AttachmentsList = @(@{ AttachmentFileByteArray = 'AQID'; AttachmentType = 3; AttachmentFileName = 'photo.png'; IsDefaultAttachment = $false }); AttachmentFormType = 112; AssociatedObjectList = @($_) } }) }
    'POST-public-api-attachments-download-guid' = @{ Run = { Save-WaspAttachment -AttachmentGuid 11111111-2222-3333-4444-555555555555 -AttachmentFileName 'a.txt' -Destination $folder }; Path = 'public-api/attachments/download/11111111-2222-3333-4444-555555555555'; Csv = $true }
    'POST-public-api-attachments-getAttachmentmetadataByAssociatedTag' = @{ Run = { Get-WaspAttachment -AssociatedTag T1 -FormName Asset }; Body = @{ AssociatedTag = 'T1'; FormName = 'Asset' } }
    'POST-public-api-attachments-getAttachmentsByAssociatedTag' = @{ Run = { Get-WaspAttachment -AssociatedTag T1 -FormName Asset -Legacy }; Body = @{ AssociatedTag = 'T1'; FormName = 'Asset' } }
    'POST-public-api-attachments-getAttachmentsByAssociatedTagsList' = @{ Run = { Get-WaspAttachment -AssociatedTag T1, T2 -FormName Asset -IncludeContent }; Body = @{ AssociatedTags = @('T1', 'T2'); FormName = 'Asset' } }

    'POST-public-api-contracts-create' = @{ Run = { New-WaspContract -ContractNumber K1 -Cost 10 -AssetTag T1 }; Body = @(@{ ContractHeader = @{ ContractNumber = 'K1'; Cost = 10 }; AssetTags = @('T1') }) }
    'POST-public-api-contracts-update' = @{ Run = { Set-WaspContract -ContractNumber K1 -Description New }; Body = @(@{ ContractNumber = 'K1'; Description = 'New' }) }
    'POST-public-api-contracts-delete' = @{ Run = { Remove-WaspContract -ContractNumber K1 }; Body = @('K1') }
    'POST-public-api-contracts-addAssets' = @{ Run = { 'T1', 'T2' | Add-WaspContractAsset -ContractNumber K1 }; Body = @{ K1 = @('T1', 'T2') } }
    'POST-public-api-contracts-removeAssets' = @{ Run = { Remove-WaspContractAsset -ContractNumber K1 -AssetTag T1 }; Body = @{ K1 = @('T1') } }
    'POST-public-api-contracts-search-exact' = @{ Run = { Get-WaspContract -ContractNumber K1 -IncludeAsset }; Body = @{ SearchString = 'K1' } }
    'POST-public-api-contracts-getcontractsbynumber' = @{ Run = { Get-WaspContract -ContractNumber K1 -ExcludeNote }; Body = @('K1') }
    'POST-public-api-contracts-getcontractsbynumberV2' = @{ Run = { Get-WaspContract -ContractNumber K1 }; Body = @('K1') }
    'POST-public-api-contracts-infosearch' = @{ Run = { Find-WaspContract -SearchPattern Sup }; Body = @{ SearchString = 'Sup' } }

    'POST-public-api-customers-createNew' = @{ Run = { New-WaspCustomer -CustomerNumber C1 -CustomerLastName Example }; Body = @{ Data = @(@{ CustomerNumber = 'C1'; CustomerLastName = 'Example' }) } }
    'POST-public-api-customers-updateExisting' = @{ Run = { Set-WaspCustomer -CustomerNumber C1 -CustomerLastName Example }; Body = @{ ApplicableFields = @('CustomerLastName'); Data = @(@{ CustomerNumber = 'C1'; CustomerLastName = 'Example' }) } }
    'POST-public-api-customers-save' = @{ Run = { Set-WaspCustomer -CustomerNumber C1 -CustomerLastName Example -CreateIfMissing }; Body = @{ ApplicableFields = @('CustomerLastName'); Data = @(@{ CustomerNumber = 'C1'; CustomerLastName = 'Example' }) } }
    'POST-public-api-customers-savestudentmodels' = @{ Run = { Sync-WaspCustomer -InputObject @{ CustomerNumber = 'C1' } -Student }; Body = @(@{ CustomerNumber = 'C1' }) }
    'POST-public-api-customers-savecustomermodels' = @{ Run = { Sync-WaspCustomer -InputObject @{ CustomerNumber = 'C1' } }; Body = @(@{ CustomerNumber = 'C1' }) }
    'POST-public-api-customers-delete' = @{ Run = { Remove-WaspCustomer -CustomerNumber C1 }; Body = @('C1') }
    'GET-public-api-customers-checkout-status-CustomerNumber' = @{ Run = { Get-WaspCustomerCheckoutStatus -CustomerNumber C1 }; Path = 'public-api/customers/checkout-status/C1' }
    'POST-public-api-customers-advancedinfosearch' = @{ Run = { Get-WaspCustomer }; Body = $paged }
    'POST-public-api-customers-GetCustomersByNumber' = @{ Run = { Get-WaspCustomer -CustomerNumber C1 }; Body = @('C1') }

    'POST-public-api-departments-create' = @{ Run = { New-WaspDepartment -DepartmentCode IT -DepartmentName 'IT department' }; Body = @(@{ DepartmentCode = 'IT'; DepartmentName = 'IT department' }) }
    'POST-public-api-departments-update' = @{ Run = { Set-WaspDepartment -DepartmentCode IT -DepartmentName 'IT department' }; Body = @(@{ DepartmentCode = 'IT'; DepartmentName = 'IT department' }) }
    'POST-public-api-departments-infosearch' = @{ Run = { Find-WaspDepartment -SearchPattern IT }; Body = @{ SearchPattern = 'IT' } }
    'POST-public-api-departments-deletedepartmentsbycode' = @{ Run = { Remove-WaspDepartment -DepartmentCode IT }; Body = @('IT') }

    'POST-public-api-employees-createNew' = @{ Run = { New-WaspEmployee -EmployeeNumber E1 -EmployeeFirstName Sam -EmployeeLastName Example }; Body = @{ Data = @(@{ EmployeeNumber = 'E1'; EmployeeFirstName = 'Sam'; EmployeeLastName = 'Example' }) } }
    'POST-public-api-employees-updateExisting' = @{ Run = { Set-WaspEmployee -EmployeeNumber E1 -EmployeeLastName Example }; Body = @{ ApplicableFields = @('EmployeeLastName'); Data = @(@{ EmployeeNumber = 'E1'; EmployeeLastName = 'Example' }) } }
    'POST-public-api-employees-save' = @{ Run = { Set-WaspEmployee -EmployeeNumber E1 -EmployeeLastName Example -CreateIfMissing }; Body = @{ ApplicableFields = @('EmployeeLastName'); Data = @(@{ EmployeeNumber = 'E1'; EmployeeLastName = 'Example' }) } }
    'POST-public-api-employees-delete' = @{ Run = { Remove-WaspEmployee -EmployeeNumber E1 }; Body = @('E1') }
    'POST-public-api-employees-search-exact' = @{ Run = { Get-WaspEmployee -EmployeeNumber E1 -Basic }; Body = @{ EmployeeNumber = 'E1' } }
    'POST-public-api-employees-advancedinfosearch' = @{ Run = { Get-WaspEmployee }; Body = $paged }
    'POST-public-api-employees-getemployeesbynumber' = @{ Run = { Get-WaspEmployee -EmployeeNumber E1 -Legacy }; Body = @(@{ SearchPattern = 'E1' }) }
    'POST-public-api-employees-getemployeesbynumber-v2' = @{ Run = { Get-WaspEmployee -EmployeeNumber E1 }; Body = @('E1') }
    'POST-public-api-employees-infosearch' = @{ Run = { Find-WaspEmployee -SearchPattern Example }; Body = @{ SearchPattern = 'Example' } }
    'GET-public-api-employees-checkout-status-EmployeeNumber' = @{ Run = { Get-WaspEmployeeCheckoutStatus -EmployeeNumber E1 }; Path = 'public-api/employees/checkout-status/E1' }
    'POST-public-api-employees-GetEmployeeByRfScanAsync' = @{ Run = { Get-WaspEmployeeByRfScan -UserIdentifier E1 }; Body = @{ UserIdentifier = 'E1' } }
    'POST-public-api-employees-saveemployeemodels' = @{ Run = { Sync-WaspEmployee -InputObject @{ EmployeeNumber = 'E1' } }; Body = @(@{ EmployeeNumber = 'E1' }) }
    'POST-public-api-employees-savestaffmodels' = @{ Run = { Sync-WaspEmployee -InputObject @{ EmployeeNumber = 'E1' } -Staff }; Body = @(@{ EmployeeNumber = 'E1' }) }

    'POST-public-api-funding-createFunding' = @{ Run = { New-WaspFunding -FundingName G1 -FundingAmount 100 -AssetTag T1 -RestrictedSite HQ }; Body = @(@{ FundingHeader = @{ FundingName = 'G1'; FundingAmount = 100 }; AssetTags = @('T1'); SiteNames = @('HQ') }) }
    'POST-public-api-funding-updateFunding' = @{ Run = { Set-WaspFunding -FundingName G1 -FundingAmount 100 }; Body = @(@{ FundingName = 'G1'; FundingAmount = 100 }) }
    'POST-public-api-funding-deleteFunding' = @{ Run = { Remove-WaspFunding -FundingName G1 }; Body = @('G1') }
    'POST-public-api-funding-addFundingAssets' = @{ Run = { Add-WaspFundingAsset -FundingName G1 -AssetTag T1 }; Body = @{ G1 = @('T1') } }
    'POST-public-api-funding-removeFundingAssets' = @{ Run = { Remove-WaspFundingAsset -FundingName G1 -AssetTag T1 }; Body = @{ G1 = @('T1') } }
    'POST-public-api-funding-addFundingRestrictedSites' = @{ Run = { Add-WaspFundingRestrictedSite -FundingName G1 -SiteName HQ }; Body = @{ G1 = @('HQ') } }
    'POST-public-api-funding-removeFundingRestrictedSites' = @{ Run = { Remove-WaspFundingRestrictedSite -FundingName G1 -SiteName HQ }; Body = @{ G1 = @('HQ') } }
    'POST-public-api-funding-search-exactname' = @{ Run = { Get-WaspFunding -FundingName G1 -IncludeAssociation }; Body = @{ SearchString = 'G1' } }
    'POST-public-api-funding-getfundingsbyname' = @{ Run = { Get-WaspFunding -FundingName G1 }; Body = @('G1') }
    'POST-public-api-funding-fundinginfosearch' = @{ Run = { Find-WaspFunding -SearchPattern G }; Body = @{ SearchString = 'G' } }

    'PUT-public-api-ic-order-SaveOrderExtraFields' = @{ Run = { Set-WaspOrderExtraField -OrderNumber O1 -OrderType PO -OrderPriority 5 -AttachmentPath $png }; Body = @{ OrderNumber = 'O1'; OrderType = 'PO'; OrderPriority = 5; AttachmentFileName = 'photo.png'; AttachmentData = 'AQID' } }

    'POST-public-api-locations-create' = @{ Run = { New-WaspLocation -SiteName HQ -LocationCode IT }; Body = @(@{ SiteName = 'HQ'; LocationCode = 'IT' }) }
    'POST-public-api-locations-update' = @{ Run = { Set-WaspLocation -SiteName HQ -LocationCode IT -LocationDescription Room }; Body = @(@{ SiteName = 'HQ'; LocationCode = 'IT'; LocationDescription = 'Room' }) }
    'POST-public-api-locations-search-exact' = @{ Run = { Get-WaspLocation -SiteName HQ -LocationCode IT -Basic }; Body = @{ SiteName = 'HQ'; LocationCode = 'IT' } }
    'POST-public-api-locations-advancedinfosearch' = @{ Run = { Get-WaspLocation }; Body = $paged }
    'POST-public-api-locations-getlocationsbycode' = @{ Run = { Get-WaspLocation -SiteName HQ -LocationCode IT }; Body = @(@{ SiteName = 'HQ'; LocationCode = 'IT' }) }
    'POST-public-api-locations-infosearch' = @{ Run = { Find-WaspLocation -SearchPattern IT -SiteName HQ }; Body = @{ LocationCode = 'IT'; SiteName = 'HQ' } }
    'POST-public-api-locations-deletelocationsbycode' = @{ Run = { Remove-WaspLocation -SiteName HQ -LocationCode IT }; Body = @(@{ LocationCode = 'IT'; SiteName = 'HQ' }) }

    'POST-public-api-manufacturers-createNew' = @{ Run = { New-WaspManufacturer -ManufacturerName Contoso }; Body = @{ Data = @(@{ ManufacturerName = 'Contoso' }) } }
    'POST-public-api-manufacturers-updateExisting' = @{ Run = { Set-WaspManufacturer -ManufacturerName Contoso -ManufacturerWebsite 'https://contoso.example' }; Body = @{ ApplicableFields = @('ManufacturerWebsite'); Data = @(@{ ManufacturerName = 'Contoso'; ManufacturerWebsite = 'https://contoso.example' }) } }

    'POST-public-api-phones-customer-save' = @{ Run = { Set-WaspCustomerPhone -CustomerNumber C1 -PhoneNumber 555-0100 -PhoneTypeName Work }; Body = @(@{ CustomerNumber = 'C1'; CustomerNo = 'C1'; PhoneNumber = '555-0100'; PhoneTypeName = 'Work' }) }
    'POST-public-api-phones-employee-save' = @{ Run = { Set-WaspEmployeePhone -EmployeeNumber E1 -PhoneNumber 555-0100 -PhoneTypeName Work }; Body = @(@{ EmployeeNumber = 'E1'; PhoneNumber = '555-0100'; PhoneTypeName = 'Work' }) }
    'POST-public-api-phones-manufacturers-save' = @{ Run = { Set-WaspManufacturerPhone -ManufacturerName Contoso -PhoneNumber 555-0100 -PhoneTypeName Work }; Body = @(@{ ManufacturerName = 'Contoso'; PhoneNumber = '555-0100'; PhoneTypeName = 'Work' }) }
    'POST-public-api-phones-supplier-save' = @{ Run = { Set-WaspVendorPhone -VendorNumber V1 -PhoneNumber 555-0100 -PhoneTypeName Work }; Body = @(@{ VendorNumber = 'V1'; PhoneNumber = '555-0100'; PhoneTypeName = 'Work' }) }

    'POST-public-api-sites-create' = @{ Run = { New-WaspSite -SiteName HQ -SiteDescription Main }; Body = @(@{ SiteName = 'HQ'; SiteDescription = 'Main' }) }
    'POST-public-api-sites-update' = @{ Run = { Set-WaspSite -SiteName HQ -SiteDescription Main }; Body = @(@{ SiteName = 'HQ'; SiteDescription = 'Main' }) }
    'POST-public-api-sites-search-exact' = @{ Run = { Get-WaspSite -SiteName HQ -Basic }; Body = @{ SearchString = 'HQ' } }
    'POST-public-api-sites-getsitesbyname' = @{ Run = { Get-WaspSite -SiteName HQ }; Body = @('HQ') }
    'POST-public-api-sites-infosearch' = @{ Run = { Find-WaspSite -SearchPattern H }; Body = @{ SearchPattern = 'H' } }
    'POST-public-api-sites-advancedinfosearch' = @{ Run = { Get-WaspSite }; Body = $paged }
    'POST-public-api-sites-deletesitesbyname' = @{ Run = { Remove-WaspSite -SiteName HQ }; Body = @('HQ') }
    'POST-public-api-sites-deletesitesbynumber' = @{ Run = { Remove-WaspSite -SiteName HQ -Legacy }; Body = @('HQ') }
    'POST-public-api-sites-getlocations-siteName' = @{ Run = { Get-WaspSiteLocation -SiteName 'Head Office' }; Path = 'public-api/sites/getlocations/Head%20Office' }
    'POST-public-api-sites-getlocationsmany' = @{ Run = { 'HQ', 'DC' | Get-WaspSiteLocation }; Body = @('HQ', 'DC') }

    'POST-public-api-systeminfo-servertype' = @{ Run = { Get-WaspServerType } }
    'POST-systeminfo-servertype' = @{ Run = { Get-WaspServerType -Legacy } }

    'POST-public-api-transactions-dispose' = @{ Run = { Invoke-WaspAssetDisposal -AssetTag T1 -DisposeReason Broken -Note n }; Body = @{ DisposeReason = 'Broken'; Note = 'n'; Assets = @(@{ AssetTag = 'T1'; Quantity = 1 }) } }
    'POST-public-api-transactions-recover' = @{ Run = { Restore-WaspAsset -AssetTag T1 -RecoverReason Found -RecordSource test }; Body = @{ RecoverReason = 'Found'; RecordSource = 'test'; AssetTags = @('T1') } }
    'POST-public-api-transactions-public-asset-move' = @{ Run = { Move-WaspAsset -AssetTag T1 -ToSiteName HQ -ToLocationCode IT }; Body = @(@{ AssetTag = 'T1'; ToSiteName = 'HQ'; ToLocationCode = 'IT' }) }
    'POST-public-api-transactions-public-api-audit-count' = @{ Run = { Invoke-WaspAssetAudit -AssetTag T1 -SiteName HQ -LocationCode IT -ClientDeviceId D1 -ApiVersion 1 }; Body = @{ ClientDeviceId = 'D1'; Requests = @(@{ AssetItemNumber = 'T1'; Quantity = 1; SpacialLocation = @{ Site = 'HQ'; Location = 'IT' } }) } }
    'POST-public-api-transactions-audit-count-v2' = @{ Run = { Invoke-WaspAssetAudit -AssetTag T1 -Quantity 0 -GroupTag G -EmployeeNumber E1 -Note n -TransactionDate $day }; Body = @{ Requests = @(@{ AssetItemNumber = 'T1'; Quantity = 0; SpacialLocation = @{ GroupTag = 'G' }; Other = @{ EmployeeNumber = 'E1'; Comments = 'n' }; TransDateUtc = $day }) } }
    'POST-public-api-transactions-public-asset-check-in' = @{ Run = { Invoke-WaspAssetCheckIn -AssetTag T1 -ToSiteName HQ -ToLocationCode IT -Comment back -TransactionDate $day }; Body = @(@{ AssetTag = 'T1'; ToSiteName = 'HQ'; ToLocationCode = 'IT'; Note = 'back'; CheckInDate = $day }) }
    'POST-public-api-transactions-public-asset-check-out' = @{ Run = { Invoke-WaspAssetCheckOut -AssetTag T1 -AssigneeType Employee -AssigneeNumber E1 -Site HQ -Location IT -Quantity 2 -DueDate $day -ClientDeviceId D1 }; Body = @(@{ AssetTag = 'T1'; EmployeeNumber = 'E1'; FromSiteName = 'HQ'; FromLocationCode = 'IT'; Quantity = 2; DueDate = $day; RecordSource = 'D1' }) }
    'POST-public-api-transactions-streamgridrequestcsv' = @{ Run = { Export-WaspTransaction -Path $csv @exportParameters }; Body = $export; Csv = $true }
    'POST-public-api-transactions-streamgridrequestarchivecsv' = @{ Run = { Export-WaspTransaction -Path $csv -Archive @exportParameters }; Body = $export; Csv = $true }
    'POST-public-api-transactions-grid-query-history-public-api' = @{ Run = { Get-WaspTransactionHistory -ForNotes }; Body = $paged }
    'POST-public-api-transactions-grid-query-history-notes-public-api' = @{ Run = { Get-WaspTransactionNote -TransactionUniqueIdentifier X1 }; Body = @('X1') }
    'POST-public-api-transactions-grid-query-transaction-history' = @{ Run = { Get-WaspTransactionHistory -Legacy }; Body = $paged }
    'POST-public-api-transactions-grid-query-transaction-history-v2' = @{ Run = { Get-WaspTransactionHistory }; Body = $paged }
    'GET-public-api-transactions-dispose-reasons' = @{ Run = { Get-WaspDisposeReason } }
    'GET-public-api-transactions-recover-reasons' = @{ Run = { Get-WaspRecoverReason } }
    'POST-public-api-transactions-public-api-reconcile' = @{ Run = { Invoke-WaspAssetReconciliation -AssetTag T1 -Quantity 3 -ApiVersion 1 }; Body = @{ Requests = @(@{ AssetItemNumber = 'T1'; Quantity = 3 }) } }
    'POST-public-api-transactions-reconcile-v2' = @{ Run = { Invoke-WaspAssetReconciliation -AssetTag T1 -Quantity 3 -SiteName HQ -LocationCode IT }; Body = @{ Requests = @(@{ AssetItemNumber = 'T1'; Quantity = 3; SpacialLocation = @{ Site = 'HQ'; Location = 'IT' } }) } }
    'POST-public-api-transactions-asset-history' = @{ Run = { Get-WaspAssetHistory -AssetTag T1 -StartDate $day }; Body = @{ AssetTag = 'T1'; StartDate = $day; PageSize = 100; PageNumber = 1 } }
    'POST-public-api-transactions-rfscan' = @{ Run = { Register-WaspRfScan -TransactionIdentifier X -Direction CheckOut -UserIdentifier E1 -AssetIdentifier T1 -VerifyAssetOwner }; Body = @{ IsCheckout = $true; IsCheckin = $false; TransactionIdentifier = 'X'; UserIdentifier = 'E1'; AssetIdentifiers = @('T1'); VerifyQualification = $false; VerifyAssetOwner = $true; VerifyMaintenanceNotOverdue = $false } }

    'GET-public-api-vendors-checkout-status-VendorNumber' = @{ Run = { Get-WaspVendorCheckoutStatus -VendorNumber V1 }; Path = 'public-api/vendors/checkout-status/V1' }
    'POST-public-api-vendors-createNew' = @{ Run = { New-WaspVendor -VendorNumber V1 -VendorName Contoso }; Body = @{ Data = @(@{ VendorNumber = 'V1'; VendorName = 'Contoso' }) } }
    'POST-public-api-vendors-updateExisting' = @{ Run = { Set-WaspVendor -VendorNumber V1 -VendorName Contoso }; Body = @{ ApplicableFields = @('VendorName'); Data = @(@{ VendorNumber = 'V1'; VendorName = 'Contoso' }) } }
    'POST-public-api-vendors-advancedinfosearch' = @{ Run = { Get-WaspVendor }; Body = $paged }
    'POST-public-api-vendors-getvendorbynumber' = @{ Run = { Get-WaspVendor -VendorNumber V1 }; Body = @('V1') }
}
