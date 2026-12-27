function Set-WaspEmployeePhone {
    <#
    .SYNOPSIS
        Creates or updates employee phone numbers.
    .DESCRIPTION
        Calls POST public-api/phones/employee/save.

        The phone type must already exist; create new types in the AssetCloud web interface.

        Needs the Edit Employee permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER EmployeeNumber
        The Employee Number associated with the Phone. Required, here or in the input object.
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
        Set-WaspEmployeePhone -EmployeeNumber 'EXAMPLE-01' -PhoneTypeName 'Cell Phone' -PhoneNumber '555-0100' -WhatIf

        Previews saving one phone number.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-phones-employee-save
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$EmployeeNumber,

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
            $record = ConvertTo-WaspRecord -Model 'SaveEmployeePhoneRequest' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'EmployeeNumber', 'PhoneTypeName', 'PhoneNumber' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['EmployeeNumber'], 'Save employee phone number')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['EmployeeNumber'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/phones/employee/save' -Batch $batch -Parameter $PSBoundParameters
    }
}
