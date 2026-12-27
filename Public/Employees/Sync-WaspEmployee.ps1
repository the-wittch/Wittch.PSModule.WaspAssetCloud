function Sync-WaspEmployee {
    <#
    .SYNOPSIS
        Creates or updates employees from directory data.
    .DESCRIPTION
        Calls POST public-api/employees/saveemployeemodels.

        The documentation describes each record only as a dictionary and does not list the field
        names, so this command sends your names unchanged and cannot check them. Try one record
        first and check the result.

        Wasp provides this endpoint for its own LDAP synchronization tool. Only the supplied records
        are touched. The endpoint is documented as performing no permission check of its own.
    .PARAMETER InputObject
        Records as hashtables or objects with named properties.
    .PARAMETER Staff
        Use POST public-api/employees/savestaffmodels. Staff are stored as employees.
    .PARAMETER IncludeEmpty
        Send blank values as null. By default they are left out.
    .PARAMETER BatchSize
        Records per request (1-500). No limit is documented for this endpoint, so keep it moderate.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        @{ EmployeeNumber = 'E-100'; EmployeeLastName = 'Example' } | Sync-WaspEmployee -WhatIf

        Previews one record.
    .INPUTS
        System.Collections.IDictionary, or objects with named properties.
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-saveemployeemodels
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-savestaffmodels
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [object]$InputObject,

        [switch]$Staff,

        [switch]$IncludeEmpty,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
        $position = 0
    }

    process {
        $position++
        try {
            $record = ConvertTo-WaspDictionaryRecord -InputObject $InputObject -IncludeEmpty:$IncludeEmpty
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }
        $name = Get-WaspRecordLabel -Record $record -Position $position
        if ($PSCmdlet.ShouldProcess($name, 'Synchronize employee')) {
            Add-WaspBatchRecord -Batch $batch -Name $name -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint $(if ($Staff) { 'public-api/employees/savestaffmodels' } else { 'public-api/employees/saveemployeemodels' }) -Batch $batch -Parameter $PSBoundParameters
    }
}
