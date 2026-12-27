function Remove-WaspDepartment {
    <#
    .SYNOPSIS
        Deletes departments.
    .DESCRIPTION
        Calls POST public-api/departments/deletedepartmentsbycode.

        A department that is still in use is not deleted.

        Needs the Delete Department permission in AssetCloud. Asks for confirmation; use
        -Confirm:$false in unattended scripts.
    .PARAMETER DepartmentCode
        One or more department identifiers. Exact values only; wildcards are not expanded.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        Remove-WaspDepartment -DepartmentCode 'EXAMPLE-01' -WhatIf

        Shows what would be deleted without deleting it.
    .EXAMPLE
        'EXAMPLE-01', 'EXAMPLE-02' | Remove-WaspDepartment

        Deletes two records after confirming each one.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-departments-deletedepartmentsbycode
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$DepartmentCode,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
    }

    process {
        foreach ($item in $DepartmentCode) {
            if ([string]::IsNullOrWhiteSpace($item)) { continue }
            if ($PSCmdlet.ShouldProcess($item, 'Delete department')) {
                Add-WaspBatchRecord -Batch $batch -Name $item.Trim() -Body $item.Trim()
            }
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/departments/deletedepartmentsbycode' -Batch $batch -Parameter $PSBoundParameters
    }
}
