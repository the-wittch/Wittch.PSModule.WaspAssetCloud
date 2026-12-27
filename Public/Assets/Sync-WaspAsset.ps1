function Sync-WaspAsset {
    <#
    .SYNOPSIS
        Updates assets matched by serial number.
    .DESCRIPTION
        Calls POST public-api/assets/saveLdapModelsByAssetSerialNumber.

        The documentation describes each record only as a dictionary and does not list the field
        names, so this command sends your names unchanged and cannot check them. Try one record
        first and check the result.

        Wasp provides this endpoint for its own LDAP synchronization tool. By default existing
        assets are only updated, not created or deleted. Wasp documents that an optional CommandWord
        entry in a record overrides this, without listing its values.
    .PARAMETER InputObject
        Records as hashtables or objects with named properties.
    .PARAMETER IncludeEmpty
        Send blank values as null. By default they are left out.
    .PARAMETER BatchSize
        Records per request (1-500). No limit is documented for this endpoint, so keep it moderate.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        @{ AssetSerialNumber = 'SN-0001'; AssetDescription = 'Loan laptop' } | Sync-WaspAsset -WhatIf

        Previews one record.
    .INPUTS
        System.Collections.IDictionary, or objects with named properties.
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-saveLdapModelsByAssetSerialNumber
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [object]$InputObject,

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
        if ($PSCmdlet.ShouldProcess($name, 'Synchronize asset by serial number')) {
            Add-WaspBatchRecord -Batch $batch -Name $name -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/assets/saveLdapModelsByAssetSerialNumber' -Batch $batch -Parameter $PSBoundParameters
    }
}
