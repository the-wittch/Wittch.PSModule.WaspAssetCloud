function Remove-WaspSite {
    <#
    .SYNOPSIS
        Deletes sites.
    .DESCRIPTION
        Calls POST public-api/sites/deletesitesbyname (or public-api/sites/deletesitesbynumber with
        -Legacy).

        A site that still has active locations cannot be deleted.

        Needs the Delete Site permission in AssetCloud. Asks for confirmation; use -Confirm:$false
        in unattended scripts.
    .PARAMETER SiteName
        One or more site identifiers. Exact values only; wildcards are not expanded.
    .PARAMETER Legacy
        Use the obsolete endpoint. Wasp documents that it forwards to the current one unchanged and
        also takes site names.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response instead of one result per record.
    .EXAMPLE
        Remove-WaspSite -SiteName 'EXAMPLE-01' -WhatIf

        Shows what would be deleted without deleting it.
    .EXAMPLE
        'EXAMPLE-01', 'EXAMPLE-02' | Remove-WaspSite

        Deletes two records after confirming each one.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.OperationResult, one per record.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-deletesitesbyname
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-sites-deletesitesbynumber
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$SiteName,

        [switch]$Legacy,

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
    }

    process {
        foreach ($item in $SiteName) {
            if ([string]::IsNullOrWhiteSpace($item)) { continue }
            if ($PSCmdlet.ShouldProcess($item, 'Delete site')) {
                Add-WaspBatchRecord -Batch $batch -Name $item.Trim() -Body $item.Trim()
            }
        }
    }

    end {
        Invoke-WaspBatch -Endpoint $(if ($Legacy) { 'public-api/sites/deletesitesbynumber' } else { 'public-api/sites/deletesitesbyname' }) -Batch $batch -Parameter $PSBoundParameters
    }
}
