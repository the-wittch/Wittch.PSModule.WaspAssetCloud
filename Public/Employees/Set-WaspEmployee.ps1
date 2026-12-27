function Set-WaspEmployee {
    <#
    .SYNOPSIS
        Updates existing employees.
    .DESCRIPTION
        Calls POST public-api/employees/updateExisting (or public-api/employees/save with
        -CreateIfMissing).

        Only the fields you supply are updated: the command lists them in ApplicableFields, because
        AssetCloud otherwise treats every field as updatable.

        Addresses and phone numbers are saved separately with Set-WaspEmployeeAddress and
        Set-WaspEmployeePhone.

        Needs the Edit Employee permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER EmployeeMiddleName
        Employees middle name
    .PARAMETER EmployeeNumber
        It is the Unique Employee Number. Required, here or in the input object.
    .PARAMETER EmployeeFirstName
        The employee's first name.
    .PARAMETER EmployeeLastName
        The employee's last name.
    .PARAMETER EmployeeTitle
        The job title the employee.
    .PARAMETER EmployeeEmail
        The email associated with the employee.
    .PARAMETER DepartmentCode
        The employee's department code.
    .PARAMETER SiteName
        The site of the location where the employee works at.
    .PARAMETER LocationCode
        The location where the employee works at.
    .PARAMETER EmployeeReportsTo
        The employee number of the employee's manager.
    .PARAMETER EmployeeNote
        This is used to add a new note to the employee.
    .PARAMETER CustomField
        Custom field values as a hashtable: @{ 'Label' = value }. Text, number and date values go to
        the matching custom field slot.
    .PARAMETER AttachmentsToAdd
        A list of attachment GUIDs to add to the employee. The attachment must already exist in the
        system.
    .PARAMETER AttachmentsToDelete
        A list of attachment GUIDs to remove from the employee.
    .PARAMETER IncludeEmpty
        Send blank input properties as null, which clears the value. By default blank properties are
        left out.
    .PARAMETER UpdateAllFields
        Do not limit the update to the supplied fields. AssetCloud then treats every field as
        updatable, so fields you did not supply can be cleared.
    .PARAMETER CreateIfMissing
        Also create employees that do not exist yet. Needs both the Create and Edit permission.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        Set-WaspEmployee -EmployeeNumber 'E-100' -DepartmentCode 'IT' -WhatIf

        Previews changing one field.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-updateExisting
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-save
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$EmployeeMiddleName,

        [string]$EmployeeNumber,

        [string]$EmployeeFirstName,

        [string]$EmployeeLastName,

        [string]$EmployeeTitle,

        [string]$EmployeeEmail,

        [string]$DepartmentCode,

        [string]$SiteName,

        [string]$LocationCode,

        [string]$EmployeeReportsTo,

        [string]$EmployeeNote,

        [Alias('CustomFields')]
        [System.Collections.IDictionary]$CustomField,

        [string[]]$AttachmentsToAdd,

        [string[]]$AttachmentsToDelete,

        [switch]$IncludeEmpty,

        [switch]$UpdateAllFields,

        [switch]$CreateIfMissing,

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
            $record = ConvertTo-WaspRecord -Model 'EmployeeModelInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'EmployeeNumber' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
            $applicable = @($record.Keys | Where-Object { $_ -ne 'EmployeeNumber' })
            if ($applicable.Count -eq 0) { throw 'There is nothing to update.' }
            if ($UpdateAllFields) { $applicable = $null }
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['EmployeeNumber'], 'Update employee')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['EmployeeNumber'] -Body $record -ApplicableField $applicable
        }
    }

    end {
        Invoke-WaspBatch -Endpoint $(if ($CreateIfMissing) { 'public-api/employees/save' } else { 'public-api/employees/updateExisting' }) -Batch $batch -Parameter $PSBoundParameters -Shape SaveRequest
    }
}
