function Set-WaspCustomerAddress {
    <#
    .SYNOPSIS
        Creates or updates customer addresses.
    .DESCRIPTION
        Calls POST public-api/addresses/customer/save (or public-api/addresses/customer/obsoletesave
        with -Legacy).

        The address type must already exist; create new types in the AssetCloud web interface.

        Needs the Edit Customer permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER CustomerNumber
        Customer number. Required, here or in the input object.
    .PARAMETER AddressLine1
        The first line of the address.
    .PARAMETER AddressLine2
        The second line of the address.
    .PARAMETER AddressLine3
        The third line of the address.
    .PARAMETER AddressLine4
        The fourth line of the address.
    .PARAMETER AddressCity
        The city name of the address.
    .PARAMETER AddressStateProvince
        The state or province name of the address.
    .PARAMETER AddressCountry
        The country name of the address.
    .PARAMETER AddressPostalCode
        The zip/postal code.
    .PARAMETER AddressTypeName
        The type of address, these are form unique. Meaning that a customer address type does not
        apply to employees. Required, here or in the input object.
    .PARAMETER ContactPhone
        The phone number at this address. This is used only for Orders.
    .PARAMETER ContactEmail
        The email address. This is used only for Orders.
    .PARAMETER IncludeEmpty
        Send blank input properties as null, which clears the value. By default blank properties are
        left out.
    .PARAMETER Legacy
        Use the endpoint that Wasp marks as obsolete, for servers that do not have its replacement.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        Set-WaspCustomerAddress -CustomerNumber 'EXAMPLE-01' -AddressTypeName 'Business' -AddressLine1 '1 Example Street' -AddressCity 'Springfield' -WhatIf

        Previews saving one address.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-addresses-customer-save
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-addresses-customer-obsoletesave
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$CustomerNumber,

        [string]$AddressLine1,

        [string]$AddressLine2,

        [string]$AddressLine3,

        [string]$AddressLine4,

        [string]$AddressCity,

        [string]$AddressStateProvince,

        [string]$AddressCountry,

        [string]$AddressPostalCode,

        [string]$AddressTypeName,

        [string]$ContactPhone,

        [string]$ContactEmail,

        [switch]$IncludeEmpty,

        [switch]$Legacy,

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
            $record = ConvertTo-WaspRecord -Model 'SaveCustomerAddressRequest' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'CustomerNumber', 'AddressTypeName' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
            # The API has two names for the customer number.
            $record['CustomerNo'] = $record['CustomerNumber']
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['CustomerNumber'], 'Save customer address')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['CustomerNumber'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint $(if ($Legacy) { 'public-api/addresses/customer/obsoletesave' } else { 'public-api/addresses/customer/save' }) -Batch $batch -Parameter $PSBoundParameters
    }
}
