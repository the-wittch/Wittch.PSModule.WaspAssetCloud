function New-WaspFunding {
    <#
    .SYNOPSIS
        Creates fundings.
    .DESCRIPTION
        Calls POST public-api/funding/createFunding.

        Needs the Create Funding permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER FundingName
        The unique readable identifier for the funding. Required, here or in the input object.
    .PARAMETER Description
        A description of the funding.
    .PARAMETER FundingAmount
        The amount of the funding.
    .PARAMETER BeginDate
        The date on which the funding started.
    .PARAMETER EndDate
        The date on which the funding will end.
    .PARAMETER Notes
        A new note to add to this fund
    .PARAMETER CustomField
        Custom field values as a hashtable: @{ 'Label' = value }. Text, number and date values go to
        the matching custom field slot.
    .PARAMETER AttachmentsToAdd
        The attachments that will be added to the funding.
    .PARAMETER AttachmentsToDelete
        The attachments that will be removed from the funding.
    .PARAMETER AssetTag
        Asset tags of fixed assets to associate.
    .PARAMETER RestrictedSite
        Site names the funding is restricted to.
    .PARAMETER IncludeEmpty
        Send blank input properties as null. By default blank properties are left out.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        New-WaspFunding -FundingName 'Grant 2026' -FundingAmount 25000 -BeginDate 2026-01-01 -RestrictedSite 'Head Office' -WhatIf

        Previews creating one funding.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-funding-createFunding
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$FundingName,

        [string]$Description,

        [decimal]$FundingAmount,

        [datetime]$BeginDate,

        [datetime]$EndDate,

        [string]$Notes,

        [Alias('CustomFields')]
        [System.Collections.IDictionary]$CustomField,

        [string[]]$AttachmentsToAdd,

        [string[]]$AttachmentsToDelete,

        [string[]]$AssetTag,

        [string[]]$RestrictedSite,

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
            $fields = ConvertTo-WaspRecord -Model 'FundingModelHeaderInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'FundingName' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
            $record = [ordered]@{ FundingHeader = $fields }
            if ($AssetTag) { $record['AssetTags'] = @($AssetTag) }
            if ($RestrictedSite) { $record['SiteNames'] = @($RestrictedSite) }
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($fields['FundingName'], 'Create funding')) {
            Add-WaspBatchRecord -Batch $batch -Name $fields['FundingName'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/funding/createFunding' -Batch $batch -Parameter $PSBoundParameters
    }
}
