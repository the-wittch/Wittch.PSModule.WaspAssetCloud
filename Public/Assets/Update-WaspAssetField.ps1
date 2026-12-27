function Update-WaspAssetField {
    <#
    .SYNOPSIS
        Updates specific fields of fixed assets.
    .DESCRIPTION
        Calls POST public-api/assets/UpdateSpecificFieldsOfFixedAssets.

        The documentation describes each record only as a dictionary and does not list the field
        names, so this command sends your names unchanged and cannot check them. Try one record
        first and check the result.

        This can also change the unique asset tag or serial number. The documentation does not say
        how the existing asset is identified in that case. Use Set-WaspAsset to send a full record
        instead. Needs the Edit Asset permission.
    .PARAMETER InputObject
        Records as hashtables or objects with named properties.
    .PARAMETER IncludeEmpty
        Send blank values as null. By default they are left out.
    .PARAMETER BatchSize
        Records per request (1-500). 500 is the documented maximum.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        @{ AssetTag = 'LAPTOP-001'; AssetDescription = 'Loan laptop' } | Update-WaspAssetField -WhatIf

        Previews one record.
    .INPUTS
        System.Collections.IDictionary, or objects with named properties.
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-assets-UpdateSpecificFieldsOfFixedAssets
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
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
        if ($PSCmdlet.ShouldProcess($name, 'Update asset fields')) {
            Add-WaspBatchRecord -Batch $batch -Name $name -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/assets/UpdateSpecificFieldsOfFixedAssets' -Batch $batch -Parameter $PSBoundParameters
    }
}
