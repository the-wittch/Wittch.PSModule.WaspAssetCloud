function Set-WaspDepartment {
    <#
    .SYNOPSIS
        Updates departments.
    .DESCRIPTION
        Calls POST public-api/departments/update.

        Needs the Edit Department permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER DepartmentCode
        This is the unique department code. Required, here or in the input object.
    .PARAMETER DepartmentName
        Optional by default; required if the tenant has marked Department Name required. This is the
        department name.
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
        Set-WaspDepartment -DepartmentCode 'IT' -DepartmentName 'IT Services' -WhatIf

        Previews renaming one department.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-departments-update
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$DepartmentCode,

        [string]$DepartmentName,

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
            $record = ConvertTo-WaspRecord -Model 'DepartmentModelInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'DepartmentCode' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['DepartmentCode'], 'Update department')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['DepartmentCode'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/departments/update' -Batch $batch -Parameter $PSBoundParameters
    }
}
