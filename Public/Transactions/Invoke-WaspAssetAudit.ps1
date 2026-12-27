function Invoke-WaspAssetAudit {
    <#
    .SYNOPSIS
        Records audit counts.
    .DESCRIPTION
        Calls POST public-api/transactions/audit-count-v2 (or public-api/audit-count with
        -ApiVersion 1).

        Records what was counted. Differences are resolved afterwards with
        Invoke-WaspAssetReconciliation. All-or-nothing: if one record of a request cannot be
        resolved, no counts of that request are recorded.

        Needs the Allow Audit permission.
    .PARAMETER AssetTag
        One or more asset tags.
    .PARAMETER Quantity
        Counted quantity. Zero records that none were found. Default 1, which is always the value
        for a fixed asset.
    .PARAMETER SiteName
        Site where the asset was counted.
    .PARAMETER LocationCode
        Location where the asset was counted.
    .PARAMETER GroupTag
        Group that contains the asset, instead of a site and location. Needs -ApiVersion 2.
    .PARAMETER EmployeeNumber
        Employee linked to the count.
    .PARAMETER Note
        Note stored with the transaction.
    .PARAMETER TransactionDate
        Date of the count. Converted to UTC, as the service requires. Defaults to the server time.
    .PARAMETER ClientDeviceId
        Name of the device or system making the change.
    .PARAMETER ApiVersion
        Version of the endpoint. Version 2 adds support for groups. Use 1 for servers that do not
        have it.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Invoke-WaspAssetAudit -AssetTag 'CABLE-USB-C' -Quantity 48 -SiteName 'Head Office' -LocationCode 'STORE-1' -WhatIf

        Previews one count.
    .EXAMPLE
        Import-Csv .\Counts.csv | Invoke-WaspAssetAudit -ClientDeviceId 'Scanner-1' -WhatIf

        Previews recording a count file with AssetTag, Quantity, SiteName and LocationCode columns.
    .INPUTS
        System.String, or objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-audit-count-v2
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-public-api-audit-count
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Tag')]
        [string[]]$AssetTag,

        [Parameter(ValueFromPipelineByPropertyName)]
        [ValidateScript({ if ($_ -ge 0) { $true } else { throw 'Quantity cannot be negative.' } })]
        [decimal]$Quantity,

        [Parameter(ValueFromPipelineByPropertyName)]
        [Alias('Site')]
        [string]$SiteName,

        [Parameter(ValueFromPipelineByPropertyName)]
        [Alias('Location')]
        [string]$LocationCode,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$GroupTag,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$EmployeeNumber,

        [Parameter(ValueFromPipelineByPropertyName)]
        [Alias('Comment')]
        [string]$Note,

        [Parameter(ValueFromPipelineByPropertyName)]
        [datetime]$TransactionDate,

        [string]$ClientDeviceId,

        [ValidateSet('1', '2')]
        [string]$ApiVersion = '2',

        [ValidateRange(1, 500)]
        [int]$BatchSize,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $batch = New-WaspBatch
    }

    process {
        foreach ($tag in $AssetTag) {
            if ([string]::IsNullOrWhiteSpace($tag)) { continue }
            $record = [ordered]@{ AssetItemNumber = $tag.Trim(); Quantity = [decimal]1 }
            Add-WaspOptionalValue -Record $record -Parameter $PSBoundParameters -Map @{ Quantity = 'Quantity' }
            $place = [ordered]@{}
            Add-WaspOptionalValue -Record $place -Parameter $PSBoundParameters -Map ([ordered]@{ Site = 'SiteName'; Location = 'LocationCode'; GroupTag = 'GroupTag' })
            if ($ApiVersion -eq '1' -and $place.Contains('GroupTag')) { throw '-GroupTag needs -ApiVersion 2.' }
            # The API spells it "SpacialLocation".
            if ($place.Count -gt 0) { $record['SpacialLocation'] = $place }
            $other = [ordered]@{}
            Add-WaspOptionalValue -Record $other -Parameter $PSBoundParameters -Map ([ordered]@{ EmployeeNumber = 'EmployeeNumber'; Comments = 'Note' })
            if ($other.Count -gt 0) { $record['Other'] = $other }
            if ($PSBoundParameters.ContainsKey('TransactionDate')) { $record['TransDateUtc'] = $TransactionDate.ToUniversalTime() }
            if ($PSCmdlet.ShouldProcess($record['AssetItemNumber'], "Record audit count of $($record['Quantity'])")) {
                Add-WaspBatchRecord -Batch $batch -Name $record['AssetItemNumber'] -Body $record
            }
        }
    }

    end {
        $endpoint = if ($ApiVersion -eq '1') { 'public-api/transactions/public-api/audit-count' } else { 'public-api/transactions/audit-count-v2' }
        $builder = {
            param($chunk)
            $body = [ordered]@{}
            if ($ClientDeviceId) { $body['ClientDeviceId'] = $ClientDeviceId }
            $body['Requests'] = @($chunk | ForEach-Object { $_.Body })
            $body
        }
        Invoke-WaspBatch -Endpoint $endpoint -Batch $batch -Parameter $PSBoundParameters -BodyBuilder $builder -Atomic
    }
}
