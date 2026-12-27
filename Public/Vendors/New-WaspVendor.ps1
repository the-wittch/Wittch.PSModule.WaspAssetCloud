function New-WaspVendor {
    <#
    .SYNOPSIS
        Creates vendors.
    .DESCRIPTION
        Calls POST public-api/vendors/createNew.

        Vendors that already exist are not changed.

        Addresses and phone numbers are saved separately with Set-WaspVendorAddress and
        Set-WaspVendorPhone.

        Needs the Create Vendor permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER VendorNumber
        The unique string identifier of the supplier. Required, here or in the input object.
    .PARAMETER VendorName
        The vendor's name.
    .PARAMETER VendorEmail
        The vendor's email
    .PARAMETER VendorWebsite
        The vendor's website
    .PARAMETER VendorContactName
        The first name of the vendor's contact
    .PARAMETER VendorContactEmail
        The last name of the vendor's contact
    .PARAMETER VendorContactPhoneNumber
        The phone number of the vendor's contact.
    .PARAMETER VendorContactCellNumber
        The cell phone number of the vendor's contact.
    .PARAMETER VendorContactFaxNumber
        The fax number of the vendor's contact.
    .PARAMETER VendorPhoneNumber
        The vendor's business phone number.
    .PARAMETER VendorFaxNumber
        The vendor's business fax number.
    .PARAMETER VendorNote
        Indicates new vendor notes.
    .PARAMETER CustomField
        Custom field values as a hashtable: @{ 'Label' = value }. Text, number and date values go to
        the matching custom field slot.
    .PARAMETER IncludeEmpty
        Send blank input properties as null, which clears the value. By default blank properties are
        left out.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        New-WaspVendor -VendorNumber 'V-100' -VendorName 'Example Supplies' -WhatIf

        Previews creating one vendor.
    .EXAMPLE
        Import-Csv .\Vendors.csv | New-WaspVendor -WhatIf

        Previews creating one record per CSV row.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-vendors-createNew
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$VendorNumber,

        [string]$VendorName,

        [string]$VendorEmail,

        [string]$VendorWebsite,

        [string]$VendorContactName,

        [string]$VendorContactEmail,

        [string]$VendorContactPhoneNumber,

        [string]$VendorContactCellNumber,

        [string]$VendorContactFaxNumber,

        [string]$VendorPhoneNumber,

        [string]$VendorFaxNumber,

        [string]$VendorNote,

        [Alias('CustomFields')]
        [System.Collections.IDictionary]$CustomField,

        [switch]$IncludeEmpty,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
    }

    process {
        try {
            $record = ConvertTo-WaspRecord -Model 'VendorModelInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'VendorNumber' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['VendorNumber'], 'Create vendor')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['VendorNumber'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/vendors/createNew' -Batch $batch -Parameter $PSBoundParameters -Shape SaveRequest
    }
}
