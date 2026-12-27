# Command reference

Run `Get-Help <command> -Full` for parameters and examples. This file is written by `Tools/Update-Documentation.ps1`.

## Assets

| Command | Purpose | Changes data |
|---|---|---|
| `Add-WaspAssetQuantity` | Adds quantity to multi-quantity assets at a location. | Yes |
| `Export-WaspAsset` | Exports assets to a CSV file on the server side. | No |
| `Find-WaspAsset` | Finds assets by tag, serial number or description. | No |
| `Get-WaspAsset` | Gets assets, with server-side filtering, sorting and paging. | No |
| `Get-WaspAssetByTag` | Gets assets by exact asset tag. | No |
| `Get-WaspAssetCheckoutStatus` | Gets the open check-outs of an asset. | No |
| `Invoke-WaspAdvancedAssetInfoSearch` | Searches assets with one field filter and returns one page (version 1 output). | No |
| `Invoke-WaspAssetInfoSearch` | Finds assets by tag, serial number or description (version 1 output). | No |
| `New-WaspAsset` | Creates fixed assets. | Yes |
| `New-WaspMultiQuantityAsset` | Creates multi-quantity assets. | Yes |
| `Set-WaspAsset` | Updates fixed assets by sending the full record. | Yes |
| `Set-WaspMultiQuantityAsset` | Updates multi-quantity assets by sending the full record. | Yes |
| `Sync-WaspAsset` | Updates assets matched by serial number. | Yes |
| `Update-WaspAssetField` | Updates specific fields of fixed assets. | Yes |

## Asset types

| Command | Purpose | Changes data |
|---|---|---|
| `Find-WaspAssetType` | Finds asset types by number or description. | No |
| `Get-WaspAssetType` | Gets asset types, by number or with filtering and paging. | No |
| `New-WaspAssetType` | Creates asset types. | Yes |
| `Remove-WaspAssetType` | Deletes asset types. | Yes |
| `Set-WaspAssetType` | Updates asset types by sending the full record. | Yes |

## Attachments

| Command | Purpose | Changes data |
|---|---|---|
| `Add-WaspAttachment` | Uploads files and attaches them to records. | Yes |
| `Get-WaspAttachment` | Lists the attachments of assets, employees, contracts and other records. | No |
| `Save-WaspAttachment` | Downloads attachments to files. | No |

## Connection

| Command | Purpose | Changes data |
|---|---|---|
| `Connect-WaspAssetCloud` | Connects this PowerShell session to an AssetCloud tenant. | No |
| `Disconnect-WaspAssetCloud` | Ends the session connection and removes its API key from memory. | No |
| `Get-WaspConfig` | Shows the current configuration without revealing the API key. | No |
| `Get-WaspServerType` | Gets the type of Wasp application at the configured address. | No |
| `New-WaspFilter` | Creates a server-side filter for the commands that have a -Filter parameter. | No |
| `Remove-WaspConfig` | Removes saved AssetCloud configuration for the current user. | No |
| `Set-WaspConfig` | Saves AssetCloud connection settings for the current user. | No |
| `Test-WaspConnection` | Checks that the tenant can be reached and accepts the API key. | No |

## Contact details

| Command | Purpose | Changes data |
|---|---|---|
| `Set-WaspCustomerAddress` | Creates or updates customer addresses. | Yes |
| `Set-WaspCustomerPhone` | Creates or updates customer phone numbers. | Yes |
| `Set-WaspEmployeeAddress` | Creates or updates employee addresses. | Yes |
| `Set-WaspEmployeePhone` | Creates or updates employee phone numbers. | Yes |
| `Set-WaspManufacturerAddress` | Creates or updates manufacturer addresses. | Yes |
| `Set-WaspManufacturerPhone` | Creates or updates manufacturer phone numbers. | Yes |
| `Set-WaspVendorAddress` | Creates or updates vendor addresses. | Yes |
| `Set-WaspVendorPhone` | Creates or updates vendor phone numbers. | Yes |

## Contracts

| Command | Purpose | Changes data |
|---|---|---|
| `Add-WaspContractAsset` | Adds assets to an existing contract. | Yes |
| `Find-WaspContract` | Finds contracts by number or description. | No |
| `Get-WaspContract` | Gets contracts by number. | No |
| `New-WaspContract` | Creates contracts. | Yes |
| `Remove-WaspContract` | Deletes contracts. | Yes |
| `Remove-WaspContractAsset` | Removes assets from an existing contract. | Yes |
| `Set-WaspContract` | Updates the header information of contracts. | Yes |

## Customers

| Command | Purpose | Changes data |
|---|---|---|
| `Get-WaspCustomer` | Gets customers, by number or with filtering and paging. | No |
| `Get-WaspCustomerCheckoutStatus` | Gets the open check-outs of a customer. | No |
| `New-WaspCustomer` | Creates customers. | Yes |
| `Remove-WaspCustomer` | Deletes customers. | Yes |
| `Set-WaspCustomer` | Updates existing customers. | Yes |
| `Sync-WaspCustomer` | Creates or updates customers from directory data. | Yes |

## Departments

| Command | Purpose | Changes data |
|---|---|---|
| `Find-WaspDepartment` | Finds departments by code or name. | No |
| `New-WaspDepartment` | Creates departments. | Yes |
| `Remove-WaspDepartment` | Deletes departments. | Yes |
| `Set-WaspDepartment` | Updates departments. | Yes |

## Employees

| Command | Purpose | Changes data |
|---|---|---|
| `Find-WaspEmployee` | Finds employees by number or name. | No |
| `Get-WaspEmployee` | Gets employees, by number or with filtering and paging. | No |
| `Get-WaspEmployeeByRfScan` | Finds the employee that matches a scanned badge. | No |
| `Get-WaspEmployeeCheckoutStatus` | Gets the open check-outs of an employee. | No |
| `New-WaspEmployee` | Creates employees. | Yes |
| `Remove-WaspEmployee` | Deletes employees. | Yes |
| `Set-WaspEmployee` | Updates existing employees. | Yes |
| `Sync-WaspEmployee` | Creates or updates employees from directory data. | Yes |

## Funding

| Command | Purpose | Changes data |
|---|---|---|
| `Add-WaspFundingAsset` | Adds assets to an existing funding. | Yes |
| `Add-WaspFundingRestrictedSite` | Adds sites to an existing funding. | Yes |
| `Find-WaspFunding` | Finds fundings by name or description. | No |
| `Get-WaspFunding` | Gets fundings by name. | No |
| `New-WaspFunding` | Creates fundings. | Yes |
| `Remove-WaspFunding` | Deletes fundings. | Yes |
| `Remove-WaspFundingAsset` | Removes assets from an existing funding. | Yes |
| `Remove-WaspFundingRestrictedSite` | Removes sites from an existing funding. | Yes |
| `Set-WaspFunding` | Updates the header information of fundings. | Yes |

## Locations

| Command | Purpose | Changes data |
|---|---|---|
| `Find-WaspLocation` | Finds locations by code or description. | No |
| `Get-WaspLocation` | Gets locations, by code or with filtering and paging. | No |
| `New-WaspLocation` | Creates locations in a site. | Yes |
| `Remove-WaspLocation` | Deletes locations. | Yes |
| `Set-WaspLocation` | Updates locations by sending the full record. | Yes |

## Manufacturers

| Command | Purpose | Changes data |
|---|---|---|
| `New-WaspManufacturer` | Creates manufacturers. | Yes |
| `Set-WaspManufacturer` | Updates existing manufacturers. | Yes |

## Orders

| Command | Purpose | Changes data |
|---|---|---|
| `Set-WaspOrderExtraField` | Updates header fields of an existing order. | Yes |

## Purchase orders

| Command | Purpose | Changes data |
|---|---|---|
| `Get-WaspPurchaseOrder` | Gets purchase orders, by number or with filtering and paging. | No |
| `New-WaspPurchaseOrder` | Creates purchase orders for multi-quantity assets. | Yes |
| `Receive-WaspPurchaseOrder` | Receives items on purchase orders. | Yes |
| `Remove-WaspPurchaseOrder` | Deletes purchase orders. | Yes |
| `Set-WaspPurchaseOrder` | Updates purchase orders by sending the full record. | Yes |
| `Set-WaspPurchaseOrderStatus` | Changes the status of purchase orders. | Yes |

## Sites

| Command | Purpose | Changes data |
|---|---|---|
| `Find-WaspSite` | Finds sites by name or description. | No |
| `Get-WaspSite` | Gets sites, by name or with filtering and paging. | No |
| `Get-WaspSiteLocation` | Lists all locations of one or more sites. | No |
| `New-WaspSite` | Creates sites. | Yes |
| `Remove-WaspSite` | Deletes sites. | Yes |
| `Set-WaspSite` | Updates sites by sending the full record. | Yes |

## Transactions

| Command | Purpose | Changes data |
|---|---|---|
| `Export-WaspTransaction` | Exports transaction history to a CSV file on the server side. | No |
| `Get-WaspAssetHistory` | Gets the transaction history of an asset, newest first. | No |
| `Get-WaspDisposeReason` | Lists the active dispose reasons. | No |
| `Get-WaspRecoverReason` | Lists the active recover reasons. | No |
| `Get-WaspTransactionHistory` | Gets transaction history, with server-side filtering, sorting and paging. | No |
| `Get-WaspTransactionNote` | Gets the notes of transactions returned by Get-WaspTransactionHistory -ForNotes. | No |
| `Invoke-WaspAssetAudit` | Records audit counts. | Yes |
| `Invoke-WaspAssetCheckIn` | Checks in assets. | Yes |
| `Invoke-WaspAssetCheckOut` | Checks out assets to an employee, customer or vendor. | Yes |
| `Invoke-WaspAssetDisposal` | Disposes assets. | Yes |
| `Invoke-WaspAssetReconciliation` | Reconciles audit differences by accepting or correcting quantities. | Yes |
| `Move-WaspAsset` | Moves assets to another site, location or group. | Yes |
| `Register-WaspRfScan` | Stages an RF-scanned check-out or check-in for later processing. | Yes |
| `Restore-WaspAsset` | Recovers disposed fixed assets. | Yes |

## Vendors

| Command | Purpose | Changes data |
|---|---|---|
| `Get-WaspVendor` | Gets vendors, by number or with filtering and paging. | No |
| `Get-WaspVendorCheckoutStatus` | Gets the open check-outs of a vendor. | No |
| `New-WaspVendor` | Creates vendors. | Yes |
| `Set-WaspVendor` | Updates existing vendors. | Yes |
