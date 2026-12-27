function Invoke-WaspAssetCheckIn {
    <#
    .SYNOPSIS
        Checks in assets.
    .DESCRIPTION
        Calls POST public-api/transactions/public/asset/check-in.

        Fixed assets need only the tag. All-or-nothing: if one record of a request fails validation,
        none of its assets are checked in. A failed or interrupted request is never repeated
        automatically.

        Needs the Allow Check In permission.
    .PARAMETER AssetTag
        One or more asset tags.
    .PARAMETER AssigneeType
        Employee, Customer or Vendor. Needed only for multi-quantity assets.
    .PARAMETER AssigneeNumber
        Number of the employee, customer or vendor.
    .PARAMETER Site
        Current site. Needed only for multi-quantity assets.
    .PARAMETER Location
        Current location code. Needed only for multi-quantity assets.
    .PARAMETER FromGroupTag
        Current group. Used only for multi-quantity assets.
    .PARAMETER ToSiteName
        New site of the asset.
    .PARAMETER ToLocationCode
        New location code of the asset.
    .PARAMETER ToGroupTag
        New group of the asset.
    .PARAMETER Quantity
        Quantity to check in. Needed only for multi-quantity assets.
    .PARAMETER TransactionDate
        Date of the transaction. Defaults to now.
    .PARAMETER Condition
        New condition of the asset. The condition must already exist.
    .PARAMETER Comment
        Note stored with the transaction.
    .PARAMETER ClientDeviceId
        Name of the device or system making the change. Stored as the record source.
    .PARAMETER BatchSize
        Records per request (1-500, the documented maximum). Defaults to the configured BatchSize.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating
        errors.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        'LAPTOP-001', 'LAPTOP-002' | Invoke-WaspAssetCheckIn -WhatIf

        Previews checking in two assets.
    .EXAMPLE
        Invoke-WaspAssetCheckIn -AssetTag 'LAPTOP-001' -ToSiteName 'Head Office' -ToLocationCode 'IT-1' -Comment 'Returned' -WhatIf

        Previews a check-in that also moves the asset.
    .INPUTS
        System.String, or objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-public-asset-check-in
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Position = 0, Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Tag')]
        [string[]]$AssetTag,

        [Parameter(ValueFromPipelineByPropertyName)]
        [ValidateSet('Employee', 'Customer', 'Vendor')]
        [string]$AssigneeType,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$AssigneeNumber,

        [Parameter(Position = 1, ValueFromPipelineByPropertyName)]
        [Alias('FromSiteName')]
        [string]$Site,

        [Parameter(Position = 2, ValueFromPipelineByPropertyName)]
        [Alias('FromLocationCode')]
        [string]$Location,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$FromGroupTag,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$ToSiteName,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$ToLocationCode,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$ToGroupTag,

        [Parameter(Position = 3, ValueFromPipelineByPropertyName)]
        [ValidateScript({ if ($_ -gt 0) { $true } else { throw 'Quantity must be greater than zero.' } })]
        [decimal]$Quantity,

        [Parameter(ValueFromPipelineByPropertyName)]
        [datetime]$TransactionDate,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$Condition,

        [Parameter(Position = 4, ValueFromPipelineByPropertyName)]
        [Alias('Note')]
        [string]$Comment,

        [Parameter(Position = 5)]
        [string]$ClientDeviceId,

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
            $record = [ordered]@{ AssetTag = $tag.Trim() }
            try {
                Resolve-WaspAssignee -Record $record -AssigneeType $AssigneeType -AssigneeNumber $AssigneeNumber
            }
            catch {
                Write-WaspInputError -ErrorRecord $_ -InputObject $tag -ThrowOnError:$ThrowOnError
                continue
            }
            Add-WaspOptionalValue -Record $record -Parameter $PSBoundParameters -Map ([ordered]@{
                    FromSiteName = 'Site'
                    FromLocationCode = 'Location'
                    FromGroupTag = 'FromGroupTag'
                    ToSiteName = 'ToSiteName'
                    ToLocationCode = 'ToLocationCode'
                    ToGroupTag = 'ToGroupTag'
                    Quantity = 'Quantity'
                    CheckInDate = 'TransactionDate'
                    Condition = 'Condition'
                    Note = 'Comment'
                    RecordSource = 'ClientDeviceId'
                })
            if ($PSCmdlet.ShouldProcess($record['AssetTag'], 'Check in asset')) {
                Add-WaspBatchRecord -Batch $batch -Name $record['AssetTag'] -Body $record
            }
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/transactions/public/asset/check-in' -Batch $batch -Parameter $PSBoundParameters -Atomic
    }
}
