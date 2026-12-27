function New-WaspSite {
    <#
    .SYNOPSIS
        Creates sites.
    .DESCRIPTION
        Calls POST public-api/sites/create.

        Needs the Create Site permission in AssetCloud.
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
        New-WaspSite -SiteName 'Head Office' -SiteDescription 'Main building' -WhatIf

        Previews creating one site.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-create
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

        if ($PSCmdlet.ShouldProcess($record['SiteName'], 'Create site')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['SiteName'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/sites/create' -Batch $batch -Parameter $PSBoundParameters
    }
}
