# API coverage

Source: [WASP AssetCloud API help](https://www.waspassetcloud.com/Help/Api), retrieved 2026-12-27.
This file is written by `Tools/Update-Documentation.ps1`. CI fails when it is out of date.

| | Operations | Share |
|---|---|---|
| Documented by Wasp | 137 | 100% |
| Implemented | 137 | 100% |
| Tested | 137 | 100% |
| Documented | 137 | 100% |
| Verified against a live tenant | 0 | 0% |

- **Implemented**: an exported command calls the route.
- **Tested**: the contract tests check the method, address, exact body, field names and types, and the documented sample response. HTTP is mocked.
- **Documented**: the command help links to the Wasp page of the operation.

Operations marked * are listed as obsolete by Wasp. Their commands use the replacement unless you add `-Legacy`.

| Resource | Method | Endpoint | PowerShell Command | Implemented | Tested | Documented | Source |
|---|---|---|---|---|---|---|---|
| ApiAddress | POST | `/public-api/addresses/customer/obsoletesave` * | `Set-WaspCustomerAddress` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-addresses-customer-obsoletesave) |
| ApiAddress | POST | `/public-api/addresses/employee/obsoletesave` * | `Set-WaspEmployeeAddress` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-addresses-employee-obsoletesave) |
| ApiAddress | POST | `/public-api/addresses/customer/save` | `Set-WaspCustomerAddress` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-addresses-customer-save) |
| ApiAddress | POST | `/public-api/addresses/employee/save` | `Set-WaspEmployeeAddress` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-addresses-employee-save) |
| ApiAddress | POST | `/public-api/addresses/manufacturers/save` | `Set-WaspManufacturerAddress` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-addresses-manufacturers-save) |
| ApiAddress | POST | `/public-api/addresses/supplier/save` | `Set-WaspVendorAddress` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-addresses-supplier-save) |
| ApiAssetPurchaseOrder | POST | `/public-api/ac/purchaseorder/create` | `New-WaspPurchaseOrder` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-create) |
| ApiAssetPurchaseOrder | POST | `/public-api/ac/purchaseorder/update` | `Set-WaspPurchaseOrder` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-update) |
| ApiAssetPurchaseOrder | POST | `/public-api/ac/purchaseorder/advancedinfosearch` * | `Get-WaspPurchaseOrder` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-advancedinfosearch) |
| ApiAssetPurchaseOrder | POST | `/public-api/ac/purchaseorder/purchaseordersearch` | `Get-WaspPurchaseOrder` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-purchaseordersearch) |
| ApiAssetPurchaseOrder | POST | `/public-api/ac/purchaseorder/getordersbynumber` | `Get-WaspPurchaseOrder` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-getordersbynumber) |
| ApiAssetPurchaseOrder | POST | `/public-api/ac/purchaseorder/deleteordersbynumber` | `Remove-WaspPurchaseOrder` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-deleteordersbynumber) |
| ApiAssetPurchaseOrder | POST | `/public-api/ac/purchaseorder/updateorderstatusbynumber` | `Set-WaspPurchaseOrderStatus` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-updateorderstatusbynumber) |
| ApiAssetPurchaseOrder | POST | `/public-api/ac/purchaseorder/receive-public` | `Receive-WaspPurchaseOrder` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-ac-purchaseorder-receive-public) |
| ApiAssets | POST | `/public-api/assets/createFixedAssets` | `New-WaspAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-createFixedAssets) |
| ApiAssets | POST | `/public-api/assets/updateFixedAssets` | `Set-WaspAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-updateFixedAssets) |
| ApiAssets | POST | `/public-api/assets/UpdateSpecificFieldsOfFixedAssets` | `Update-WaspAssetField` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-UpdateSpecificFieldsOfFixedAssets) |
| ApiAssets | POST | `/public-api/assets/createMultiQuantityAssets` | `New-WaspMultiQuantityAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-createMultiQuantityAssets) |
| ApiAssets | POST | `/public-api/assets/updateMultiQuantityAssets` | `Set-WaspMultiQuantityAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-updateMultiQuantityAssets) |
| ApiAssets | POST | `/public-api/assets/AddAssetQuantity` | `Add-WaspAssetQuantity` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-AddAssetQuantity) |
| ApiAssets | POST | `/public-api/assets/getAssetsByTags` | `Get-WaspAssetByTag` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-getAssetsByTags) |
| ApiAssets | POST | `/public-api/assets/getAssetsByTagsLight` | `Get-WaspAssetByTag` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-getAssetsByTagsLight) |
| ApiAssets | POST | `/public-api/assets/assetinfosearch` | `Find-WaspAsset`, `Invoke-WaspAssetInfoSearch` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-assetinfosearch) |
| ApiAssets | POST | `/public-api/assets/assetadvancedinfosearch` | `Get-WaspAsset`, `Invoke-WaspAdvancedAssetInfoSearch` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-assetadvancedinfosearch) |
| ApiAssets | GET | `/public-api/assets/checkout-status/{AssetTag}` | `Get-WaspAssetCheckoutStatus` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-assets-checkout-status-AssetTag) |
| ApiAssets | POST | `/public-api/assets/saveLdapModelsByAssetSerialNumber` | `Sync-WaspAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-saveLdapModelsByAssetSerialNumber) |
| ApiAssets | POST | `/public-api/assets/streamgridrequestcsvflat` | `Export-WaspAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-streamgridrequestcsvflat) |
| ApiAssets | POST | `/public-api/assets/streamgridrequestcsvunique` | `Export-WaspAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-streamgridrequestcsvunique) |
| ApiAssets | POST | `/public-api/assets/streamgridrequestcsvmqa` | `Export-WaspAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-streamgridrequestcsvmqa) |
| ApiAssetTypes | POST | `/public-api/asset-types/create` | `New-WaspAssetType` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-create) |
| ApiAssetTypes | POST | `/public-api/asset-types/update` | `Set-WaspAssetType` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-update) |
| ApiAssetTypes | POST | `/public-api/asset-types/getassettypesbynumber` | `Get-WaspAssetType` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-getassettypesbynumber) |
| ApiAssetTypes | POST | `/public-api/asset-types/infosearch` | `Find-WaspAssetType` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-infosearch) |
| ApiAssetTypes | POST | `/public-api/asset-types/advancedinfosearch` | `Get-WaspAssetType` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-advancedinfosearch) |
| ApiAssetTypes | POST | `/public-api/asset-types/deleteassettypesbynumber` | `Remove-WaspAssetType` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-deleteassettypesbynumber) |
| ApiAssetTypes | POST | `/public-api/asset-types/simple/all` | `Get-WaspAssetType` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-asset-types-simple-all) |
| ApiAttachments | POST | `/public-api/attachments/uplodAttachmentsForForms` | `Add-WaspAttachment` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-uplodAttachmentsForForms) |
| ApiAttachments | POST | `/public-api/attachments/uplodBatchAttachmentsForForms` | `Add-WaspAttachment` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-uplodBatchAttachmentsForForms) |
| ApiAttachments | POST | `/public-api/attachments/download/{guid}` | `Save-WaspAttachment` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-download-guid) |
| ApiAttachments | POST | `/public-api/attachments/getAttachmentmetadataByAssociatedTag` | `Get-WaspAttachment` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-getAttachmentmetadataByAssociatedTag) |
| ApiAttachments | POST | `/public-api/attachments/getAttachmentsByAssociatedTag` * | `Get-WaspAttachment` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-getAttachmentsByAssociatedTag) |
| ApiAttachments | POST | `/public-api/attachments/getAttachmentsByAssociatedTagsList` | `Get-WaspAttachment` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-getAttachmentsByAssociatedTagsList) |
| ApiContracts | POST | `/public-api/contracts/create` | `New-WaspContract` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-create) |
| ApiContracts | POST | `/public-api/contracts/update` | `Set-WaspContract` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-update) |
| ApiContracts | POST | `/public-api/contracts/delete` | `Remove-WaspContract` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-delete) |
| ApiContracts | POST | `/public-api/contracts/addAssets` | `Add-WaspContractAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-addAssets) |
| ApiContracts | POST | `/public-api/contracts/removeAssets` | `Remove-WaspContractAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-removeAssets) |
| ApiContracts | POST | `/public-api/contracts/search/exact` | `Get-WaspContract` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-search-exact) |
| ApiContracts | POST | `/public-api/contracts/getcontractsbynumber` | `Get-WaspContract` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-getcontractsbynumber) |
| ApiContracts | POST | `/public-api/contracts/getcontractsbynumberV2` | `Get-WaspContract` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-getcontractsbynumberV2) |
| ApiContracts | POST | `/public-api/contracts/infosearch` | `Find-WaspContract` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-infosearch) |
| ApiCustomer | POST | `/public-api/customers/createNew` | `New-WaspCustomer` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-customers-createNew) |
| ApiCustomer | POST | `/public-api/customers/updateExisting` | `Set-WaspCustomer` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-customers-updateExisting) |
| ApiCustomer | POST | `/public-api/customers/save` | `Set-WaspCustomer` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-customers-save) |
| ApiCustomer | POST | `/public-api/customers/savestudentmodels` | `Sync-WaspCustomer` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-customers-savestudentmodels) |
| ApiCustomer | POST | `/public-api/customers/savecustomermodels` | `Sync-WaspCustomer` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-customers-savecustomermodels) |
| ApiCustomer | POST | `/public-api/customers/delete` | `Remove-WaspCustomer` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-customers-delete) |
| ApiCustomer | GET | `/public-api/customers/checkout-status/{CustomerNumber}` | `Get-WaspCustomerCheckoutStatus` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-customers-checkout-status-CustomerNumber) |
| ApiCustomer | POST | `/public-api/customers/advancedinfosearch` | `Get-WaspCustomer` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-customers-advancedinfosearch) |
| ApiCustomer | POST | `/public-api/customers/GetCustomersByNumber` | `Get-WaspCustomer` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-customers-GetCustomersByNumber) |
| ApiDepartments | POST | `/public-api/departments/create` | `New-WaspDepartment` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-departments-create) |
| ApiDepartments | POST | `/public-api/departments/update` | `Set-WaspDepartment` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-departments-update) |
| ApiDepartments | POST | `/public-api/departments/infosearch` | `Find-WaspDepartment` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-departments-infosearch) |
| ApiDepartments | POST | `/public-api/departments/deletedepartmentsbycode` | `Remove-WaspDepartment` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-departments-deletedepartmentsbycode) |
| ApiEmployee | POST | `/public-api/employees/createNew` | `New-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-createNew) |
| ApiEmployee | POST | `/public-api/employees/updateExisting` | `Set-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-updateExisting) |
| ApiEmployee | POST | `/public-api/employees/save` | `Set-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-save) |
| ApiEmployee | POST | `/public-api/employees/delete` | `Remove-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-delete) |
| ApiEmployee | POST | `/public-api/employees/search/exact` | `Get-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-search-exact) |
| ApiEmployee | POST | `/public-api/employees/advancedinfosearch` | `Get-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-advancedinfosearch) |
| ApiEmployee | POST | `/public-api/employees/getemployeesbynumber` | `Get-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-getemployeesbynumber) |
| ApiEmployee | POST | `/public-api/employees/getemployeesbynumber-v2` | `Get-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-getemployeesbynumber-v2) |
| ApiEmployee | POST | `/public-api/employees/infosearch` | `Find-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-infosearch) |
| ApiEmployee | GET | `/public-api/employees/checkout-status/{EmployeeNumber}` | `Get-WaspEmployeeCheckoutStatus` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-employees-checkout-status-EmployeeNumber) |
| ApiEmployee | POST | `/public-api/employees/GetEmployeeByRfScanAsync` | `Get-WaspEmployeeByRfScan` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-GetEmployeeByRfScanAsync) |
| ApiEmployee | POST | `/public-api/employees/saveemployeemodels` | `Sync-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-saveemployeemodels) |
| ApiEmployee | POST | `/public-api/employees/savestaffmodels` | `Sync-WaspEmployee` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-savestaffmodels) |
| ApiFunding | POST | `/public-api/funding/createFunding` | `New-WaspFunding` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-createFunding) |
| ApiFunding | POST | `/public-api/funding/updateFunding` | `Set-WaspFunding` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-updateFunding) |
| ApiFunding | POST | `/public-api/funding/deleteFunding` | `Remove-WaspFunding` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-deleteFunding) |
| ApiFunding | POST | `/public-api/funding/addFundingAssets` | `Add-WaspFundingAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-addFundingAssets) |
| ApiFunding | POST | `/public-api/funding/removeFundingAssets` | `Remove-WaspFundingAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-removeFundingAssets) |
| ApiFunding | POST | `/public-api/funding/addFundingRestrictedSites` | `Add-WaspFundingRestrictedSite` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-addFundingRestrictedSites) |
| ApiFunding | POST | `/public-api/funding/removeFundingRestrictedSites` | `Remove-WaspFundingRestrictedSite` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-removeFundingRestrictedSites) |
| ApiFunding | POST | `/public-api/funding/search/exactname` | `Get-WaspFunding` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-search-exactname) |
| ApiFunding | POST | `/public-api/funding/getfundingsbyname` | `Get-WaspFunding` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-getfundingsbyname) |
| ApiFunding | POST | `/public-api/funding/fundinginfosearch` | `Find-WaspFunding` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-fundinginfosearch) |
| ApiItemOrder | PUT | `/public-api/ic/order/SaveOrderExtraFields` | `Set-WaspOrderExtraField` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=PUT-public-api-ic-order-SaveOrderExtraFields) |
| ApiLocations | POST | `/public-api/locations/create` | `New-WaspLocation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-create) |
| ApiLocations | POST | `/public-api/locations/update` | `Set-WaspLocation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-update) |
| ApiLocations | POST | `/public-api/locations/search/exact` | `Get-WaspLocation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-search-exact) |
| ApiLocations | POST | `/public-api/locations/advancedinfosearch` | `Get-WaspLocation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-advancedinfosearch) |
| ApiLocations | POST | `/public-api/locations/getlocationsbycode` | `Get-WaspLocation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-getlocationsbycode) |
| ApiLocations | POST | `/public-api/locations/infosearch` | `Find-WaspLocation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-infosearch) |
| ApiLocations | POST | `/public-api/locations/deletelocationsbycode` | `Remove-WaspLocation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-deletelocationsbycode) |
| ApiManufacturers | POST | `/public-api/manufacturers/createNew` | `New-WaspManufacturer` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-manufacturers-createNew) |
| ApiManufacturers | POST | `/public-api/manufacturers/updateExisting` | `Set-WaspManufacturer` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-manufacturers-updateExisting) |
| ApiPhone | POST | `/public-api/phones/customer/save` | `Set-WaspCustomerPhone` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-phones-customer-save) |
| ApiPhone | POST | `/public-api/phones/employee/save` | `Set-WaspEmployeePhone` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-phones-employee-save) |
| ApiPhone | POST | `/public-api/phones/manufacturers/save` | `Set-WaspManufacturerPhone` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-phones-manufacturers-save) |
| ApiPhone | POST | `/public-api/phones/supplier/save` | `Set-WaspVendorPhone` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-phones-supplier-save) |
| ApiSites | POST | `/public-api/sites/create` | `New-WaspSite` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-create) |
| ApiSites | POST | `/public-api/sites/update` | `Set-WaspSite` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-update) |
| ApiSites | POST | `/public-api/sites/search/exact` | `Get-WaspSite` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-search-exact) |
| ApiSites | POST | `/public-api/sites/getsitesbyname` | `Get-WaspSite` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-getsitesbyname) |
| ApiSites | POST | `/public-api/sites/infosearch` | `Find-WaspSite` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-infosearch) |
| ApiSites | POST | `/public-api/sites/advancedinfosearch` | `Get-WaspSite` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-advancedinfosearch) |
| ApiSites | POST | `/public-api/sites/deletesitesbyname` | `Remove-WaspSite` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-deletesitesbyname) |
| ApiSites | POST | `/public-api/sites/deletesitesbynumber` * | `Remove-WaspSite` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-deletesitesbynumber) |
| ApiSites | POST | `/public-api/sites/getlocations/{siteName}` | `Get-WaspSiteLocation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-getlocations-siteName) |
| ApiSites | POST | `/public-api/sites/getlocationsmany` | `Get-WaspSiteLocation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-getlocationsmany) |
| ApiSystemInfo | POST | `/public-api/systeminfo/servertype` | `Get-WaspServerType`, `Test-WaspConnection` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-systeminfo-servertype) |
| ApiTransactions | POST | `/public-api/transactions/dispose` | `Invoke-WaspAssetDisposal` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-dispose) |
| ApiTransactions | POST | `/public-api/transactions/recover` | `Restore-WaspAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-recover) |
| ApiTransactions | POST | `/public-api/transactions/public/asset/move` | `Move-WaspAsset` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-public-asset-move) |
| ApiTransactions | POST | `/public-api/transactions/public-api/audit-count` | `Invoke-WaspAssetAudit` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-public-api-audit-count) |
| ApiTransactions | POST | `/public-api/transactions/audit-count-v2` | `Invoke-WaspAssetAudit` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-audit-count-v2) |
| ApiTransactions | POST | `/public-api/transactions/public/asset/check-in` | `Invoke-WaspAssetCheckIn` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-public-asset-check-in) |
| ApiTransactions | POST | `/public-api/transactions/public/asset/check-out` | `Invoke-WaspAssetCheckOut` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-public-asset-check-out) |
| ApiTransactions | POST | `/public-api/transactions/streamgridrequestcsv` | `Export-WaspTransaction` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-streamgridrequestcsv) |
| ApiTransactions | POST | `/public-api/transactions/streamgridrequestarchivecsv` | `Export-WaspTransaction` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-streamgridrequestarchivecsv) |
| ApiTransactions | POST | `/public-api/transactions/grid-query/history-public-api` | `Get-WaspTransactionHistory` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-grid-query-history-public-api) |
| ApiTransactions | POST | `/public-api/transactions/grid-query/history-notes-public-api` | `Get-WaspTransactionNote` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-grid-query-history-notes-public-api) |
| ApiTransactions | POST | `/public-api/transactions/grid-query/transaction-history` * | `Get-WaspTransactionHistory` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-grid-query-transaction-history) |
| ApiTransactions | POST | `/public-api/transactions/grid-query/transaction-history-v2` | `Get-WaspTransactionHistory` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-grid-query-transaction-history-v2) |
| ApiTransactions | GET | `/public-api/transactions/dispose/reasons` | `Get-WaspDisposeReason` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-transactions-dispose-reasons) |
| ApiTransactions | GET | `/public-api/transactions/recover/reasons` | `Get-WaspRecoverReason` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-transactions-recover-reasons) |
| ApiTransactions | POST | `/public-api/transactions/public-api/reconcile` | `Invoke-WaspAssetReconciliation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-public-api-reconcile) |
| ApiTransactions | POST | `/public-api/transactions/reconcile-v2` | `Invoke-WaspAssetReconciliation` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-reconcile-v2) |
| ApiTransactions | POST | `/public-api/transactions/asset/history` | `Get-WaspAssetHistory` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-asset-history) |
| ApiTransactions | POST | `/public-api/transactions/rfscan` | `Register-WaspRfScan` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-rfscan) |
| ApiVendor | GET | `/public-api/vendors/checkout-status/{VendorNumber}` | `Get-WaspVendorCheckoutStatus` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-vendors-checkout-status-VendorNumber) |
| ApiVendor | POST | `/public-api/vendors/createNew` | `New-WaspVendor` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-vendors-createNew) |
| ApiVendor | POST | `/public-api/vendors/updateExisting` | `Set-WaspVendor` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-vendors-updateExisting) |
| ApiVendor | POST | `/public-api/vendors/advancedinfosearch` | `Get-WaspVendor` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-vendors-advancedinfosearch) |
| ApiVendor | POST | `/public-api/vendors/getvendorbynumber` | `Get-WaspVendor` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-vendors-getvendorbynumber) |
| SystemInfo | POST | `/systeminfo/servertype` | `Get-WaspServerType` | Yes | Yes | Yes | [Wasp](https://www.waspassetcloud.com/Help/Details?apiId=POST-systeminfo-servertype) |
