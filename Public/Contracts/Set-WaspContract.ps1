function Set-WaspContract {
    <#
    .SYNOPSIS
        Updates the header information of contracts.
    .DESCRIPTION
        Calls POST public-api/contracts/update.

        The documentation does not say that omitted fields keep their current value. Retrieve the
        record, change it, and send the whole record back rather than sending only the changed
        fields.

        Linked assets are not affected; use Add-WaspContractAsset and Remove-WaspContractAsset.

        Needs the Edit Contract permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER ContractNumber
        It is a unique readable identifier for the contract. Required, here or in the input object.
    .PARAMETER Description
        A brief description of the contract.
    .PARAMETER Cost
        Indicates the cost of the contract.
    .PARAMETER BeginDate
        It is the date on which the contract started.
    .PARAMETER EndDate
        It is the date on which the contract will end.
    .PARAMETER IsSoftwareContract
        This indicates that the contract contains a software license.
    .PARAMETER LicenseCount
        Indicates the number of licenses associated with this contract.
    .PARAMETER Notes
        Notes about this contract.
    .PARAMETER VendorNumber
        It is a vendor number associated with this contract, often where the contract was purchased
        from.
    .PARAMETER CustomField
        Custom field values as a hashtable: @{ 'Label' = value }. Text, number and date values go to
        the matching custom field slot.
    .PARAMETER AttachmentsToAdd
        It is the attachments that will be added to the contract.
    .PARAMETER AttachmentsToDelete
        It is the attachments that will be removed from the contract.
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
        Import-Csv .\Records.csv | Set-WaspContract -WhatIf

        Shows what would be sent for each CSV row without changing anything.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-update
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$ContractNumber,

        [string]$Description,

        [decimal]$Cost,

        [datetime]$BeginDate,

        [datetime]$EndDate,

        [bool]$IsSoftwareContract,

        [int]$LicenseCount,

        [object[]]$Notes,

        [string]$VendorNumber,

        [Alias('CustomFields')]
        [System.Collections.IDictionary]$CustomField,

        [string[]]$AttachmentsToAdd,

        [string[]]$AttachmentsToDelete,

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
            $record = ConvertTo-WaspRecord -Model 'ContractModelHeaderInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'ContractNumber' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['ContractNumber'], 'Update contract')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['ContractNumber'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/contracts/update' -Batch $batch -Parameter $PSBoundParameters
    }
}
