function Set-WaspCustomerPhone {
    <#
    .SYNOPSIS
        Creates or updates customer phone numbers.
    .DESCRIPTION
        Calls POST public-api/phones/customer/save.

        The phone type must already exist; create new types in the AssetCloud web interface.

        Needs the Edit Customer permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER CustomerNumber
        Customer number. Required, here or in the input object.
    .PARAMETER PhoneNumber
        Indicates phone number. Required, here or in the input object.
    .PARAMETER PhoneExtension
        Indicates phone number extension.
    .PARAMETER PhoneTypeName
        Indicates the type of phone number (for example Cell Phone, Fax). Required, here or in the
        input object.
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
        Set-WaspCustomerPhone -CustomerNumber 'EXAMPLE-01' -PhoneTypeName 'Cell Phone' -PhoneNumber '555-0100' -WhatIf

        Previews saving one phone number.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-phones-customer-save
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$CustomerNumber,

        [string]$PhoneNumber,

        [string]$PhoneExtension,

        [string]$PhoneTypeName,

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
            $record = ConvertTo-WaspRecord -Model 'SaveCustomerPhoneRequest' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'CustomerNumber', 'PhoneTypeName', 'PhoneNumber' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
            # The API has two names for the customer number.
            $record['CustomerNo'] = $record['CustomerNumber']
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['CustomerNumber'], 'Save customer phone number')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['CustomerNumber'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/phones/customer/save' -Batch $batch -Parameter $PSBoundParameters
    }
}
