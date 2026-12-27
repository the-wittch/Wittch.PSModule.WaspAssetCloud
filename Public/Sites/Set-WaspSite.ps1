function Set-WaspSite {
    <#
    .SYNOPSIS
        Updates sites by sending the full record.
    .DESCRIPTION
        Calls POST public-api/sites/update.

        The documentation does not say that omitted fields keep their current value. Retrieve the
        record, change it, and send the whole record back rather than sending only the changed
        fields.

        Needs the Edit Site permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER SiteName
        This is the unique site name. Required, here or in the input object.
    .PARAMETER SiteDescription
        Indicates the site description.
    .PARAMETER SiteNotes
        This is used to add a new note to a site.
    .PARAMETER AccessAllCatgories
        This is set to true if all categories are allowed at this site.
    .PARAMETER CustomField
        Custom field values as a hashtable: @{ 'Label' = value }. Text, number and date values go to
        the matching custom field slot.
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
        Import-Csv .\Records.csv | Set-WaspSite -WhatIf

        Shows what would be sent for each CSV row without changing anything.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-update
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$SiteName,

        [string]$SiteDescription,

        [string]$SiteNotes,

        [bool]$AccessAllCatgories,

        [Alias('CustomFields')]
        [System.Collections.IDictionary]$CustomField,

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
            $record = ConvertTo-WaspRecord -Model 'SiteModelInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'SiteName' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['SiteName'], 'Update site')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['SiteName'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/sites/update' -Batch $batch -Parameter $PSBoundParameters
    }
}
