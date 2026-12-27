function Remove-WaspLocation {
    <#
    .SYNOPSIS
        Deletes locations.
    .DESCRIPTION
        Calls POST public-api/locations/deletelocationsbycode. AssetCloud marks a deleted location as
        inactive. A location that still holds quantity or has active child locations is not deleted.

        Needs the Delete Location permission and access to the site. Asks for confirmation; use
        -Confirm:$false in unattended scripts.
    .PARAMETER SiteName
        Site that contains the location. Codes are unique only within a site.
    .PARAMETER LocationCode
        One or more exact location codes.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        Remove-WaspLocation -SiteName 'Head Office' -LocationCode 'IT-9' -WhatIf

        Shows what would be deleted without deleting it.
    .EXAMPLE
        Import-Csv .\OldLocations.csv | Remove-WaspLocation

        Deletes the locations in the SiteName and LocationCode columns after confirmation.
    .INPUTS
        Objects with SiteName and LocationCode properties.
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-locations-deletelocationsbycode
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]$SiteName,

        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$LocationCode,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
    }

    process {
        foreach ($code in $LocationCode) {
            if ([string]::IsNullOrWhiteSpace($code) -or [string]::IsNullOrWhiteSpace($SiteName)) { continue }
            $name = "$($SiteName.Trim())/$($code.Trim())"
            if ($PSCmdlet.ShouldProcess($name, 'Delete location')) {
                Add-WaspBatchRecord -Batch $batch -Name $name -Body ([ordered]@{ LocationCode = $code.Trim(); SiteName = $SiteName.Trim() })
            }
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/locations/deletelocationsbycode' -Batch $batch -Parameter $PSBoundParameters
    }
}
