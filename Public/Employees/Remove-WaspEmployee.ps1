function Remove-WaspEmployee {
    <#
    .SYNOPSIS
        Deletes employees.
    .DESCRIPTION
        Calls POST public-api/employees/delete.

        An employee with assets checked out, or who owns an active asset, is not deleted. Deleting
        an employee also removes their addresses and phone numbers and unassigns their maintenance.

        Needs the Delete Employee permission in AssetCloud. Asks for confirmation; use
        -Confirm:$false in unattended scripts.
    .PARAMETER EmployeeNumber
        One or more employee identifiers. Exact values only; wildcards are not expanded.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        Remove-WaspEmployee -EmployeeNumber 'EXAMPLE-01' -WhatIf

        Shows what would be deleted without deleting it.
    .EXAMPLE
        'EXAMPLE-01', 'EXAMPLE-02' | Remove-WaspEmployee

        Deletes two records after confirming each one.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-delete
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$EmployeeNumber,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
    }

    process {
        foreach ($item in $EmployeeNumber) {
            if ([string]::IsNullOrWhiteSpace($item)) { continue }
            if ($PSCmdlet.ShouldProcess($item, 'Delete employee')) {
                Add-WaspBatchRecord -Batch $batch -Name $item.Trim() -Body $item.Trim()
            }
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/employees/delete' -Batch $batch -Parameter $PSBoundParameters
    }
}
