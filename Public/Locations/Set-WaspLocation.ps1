function Set-WaspLocation {
    <#
    .SYNOPSIS
        Updates locations by sending the full record.
    .DESCRIPTION
        Calls POST public-api/locations/update.

        The documentation does not say that omitted fields keep their current value. Retrieve the
        record, change it, and send the whole record back rather than sending only the changed
        fields.

        Needs the Edit Location permission in AssetCloud.
    .PARAMETER InputObject
        Records from the pipeline: CSV rows, hashtables or objects whose property names match the
        parameters below. Explicit parameters override them.
    .PARAMETER SiteName
        It is the unique site name. Required, here or in the input object.
    .PARAMETER LocationCode
        It is unique within the specified site and location code. Required, here or in the input
        object.
    .PARAMETER LocationDescription
        It is the description of the location.
    .PARAMETER LocationNotes
        It is to add new note to a location.
    .PARAMETER CustomField
        Custom field values as a hashtable: @{ 'Label' = value }. Text, number and date values go to
        the matching custom field slot.
    .PARAMETER LocationWidth
        Indicates the width of the location.
    .PARAMETER LocationHeight
        Indicates the height of the location.
    .PARAMETER LocationDepth
        Indicates the depth of the location.
    .PARAMETER DimensionUnit
        Indicates how the width, height, and depth are measured, for example feet, yards, inches.
    .PARAMETER LocationVolume
        Indicates how much volume the location has.
    .PARAMETER LocationMaxWeight
        Indicates the maximum weight the location can support.
    .PARAMETER WeightUnit
        Indicates how the weight is measured, for example pounds, tons.
    .PARAMETER LocationMaxVolume
        Indicates the maximum volume the location can hold.
    .PARAMETER VolumeUnit
        Indicates how the volume is measured.
    .PARAMETER ParentLocation
        Indicates the parent location where this location belongs within the same site.
    .PARAMETER ChildrenLocations
        Indicates the number of locations with this location as a parent.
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
        Import-Csv .\Records.csv | Set-WaspLocation -WhatIf

        Shows what would be sent for each CSV row without changing anything.
    .INPUTS
        Objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-update
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(ValueFromPipeline)]
        [object]$InputObject,

        [string]$SiteName,

        [string]$LocationCode,

        [string]$LocationDescription,

        [string]$LocationNotes,

        [Alias('CustomFields')]
        [System.Collections.IDictionary]$CustomField,

        [decimal]$LocationWidth,

        [decimal]$LocationHeight,

        [decimal]$LocationDepth,

        [string]$DimensionUnit,

        [decimal]$LocationVolume,

        [decimal]$LocationMaxWeight,

        [string]$WeightUnit,

        [decimal]$LocationMaxVolume,

        [string]$VolumeUnit,

        [string]$ParentLocation,

        [int]$ChildrenLocations,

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
            $record = ConvertTo-WaspRecord -Model 'LocationModelInfo' -InputObject $InputObject -Parameter $PSBoundParameters -Required 'SiteName', 'LocationCode' -IncludeEmpty:$IncludeEmpty -WarnedColumn $batch.WarnedColumn
        }
        catch {
            Write-WaspInputError -ErrorRecord $_ -InputObject $InputObject -ThrowOnError:$ThrowOnError
            return
        }

        if ($PSCmdlet.ShouldProcess($record['LocationCode'], 'Update location')) {
            Add-WaspBatchRecord -Batch $batch -Name $record['LocationCode'] -Body $record
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/locations/update' -Batch $batch -Parameter $PSBoundParameters
    }
}
