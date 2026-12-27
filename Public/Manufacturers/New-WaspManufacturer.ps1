function New-WaspManufacturer {
    <#
    .SYNOPSIS
        Creates manufacturers.
    .DESCRIPTION
        Calls POST public-api/manufacturers/createNew.

        Manufacturers that already exist are not changed.

        Addresses and phone numbers are saved separately with Set-WaspManufacturerAddress and
        Set-WaspManufacturerPhone.

        Needs the Create Manufacturer permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER ManufacturerName
        Unique manufacturer name. Required, here or in the input object.
    .PARAMETER ManufacturerEmail
        The manufacturer's email.
    .PARAMETER ManufacturerWebsite
        The manufacturer's website.
    .PARAMETER ManufacturerContactName
        Name of the manufacturer's contact.
    .PARAMETER ManufacturerContactEmail
        Email of the manufacturer's contact.
    .PARAMETER ManufacturerContactCellNumber
        The cell phone number of the manufacturer's contact.
    .PARAMETER ManufacturerPhoneNumber
        The manufacturer's business phone number.
    .PARAMETER ManufacturerContactPhoneNumber
        The phone number of the manufacturer's contact.
    .PARAMETER ManufacturerFaxNumber
        The manufacturer's business fax number.
    .PARAMETER ManufacturerContactFaxNumber
        The fax number of the manufacturer's contact.
    .PARAMETER ManufacturerNote
        Indicates new manufacturer notes.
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
        New-WaspManufacturer -ManufacturerName 'Example Corp' -ManufacturerWebsite 'https://example.com' -WhatIf

        Previews creating one manufacturer.
    .EXAMPLE
        Import-Csv .\Manufacturers.csv | New-WaspManufacturer -WhatIf

        Previews creating one record per CSV row.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-manufacturers-createNew
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$ManufacturerName,

        [string]$ManufacturerEmail,

        [string]$ManufacturerWebsite,

        [string]$ManufacturerContactName,

        [string]$ManufacturerContactEmail,

        [string]$ManufacturerContactCellNumber,

        [string]$ManufacturerPhoneNumber,

        [string]$ManufacturerContactPhoneNumber,

        [string]$ManufacturerFaxNumber,

        [string]$ManufacturerContactFaxNumber,

        [string]$ManufacturerNote,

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
            $record = ConvertTo-WaspRecord -Model 'ManufacturerModelInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'ManufacturerName' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['ManufacturerName'], 'Create manufacturer')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['ManufacturerName'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/manufacturers/createNew' -Batch $batch -Parameter $PSBoundParameters -Shape SaveRequest
    }
}
