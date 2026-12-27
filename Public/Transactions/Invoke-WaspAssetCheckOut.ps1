function Invoke-WaspAssetCheckOut {
    <#
    .SYNOPSIS
        Checks out assets to an employee, customer or vendor.
    .DESCRIPTION
        Calls POST public-api/transactions/public/asset/check-out.

        Fixed assets need only the tag and the assignee. Not all-or-nothing: valid records are
        checked out even when others in the same request fail. A failed or interrupted request is
        never repeated automatically.

        Needs the Allow Check Out permission.
    .PARAMETER AssetTag
        One or more asset tags.
    .PARAMETER AssigneeType
        Employee, Customer or Vendor.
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
        Quantity to check out. Needed only for multi-quantity assets.
    .PARAMETER DueDate
        Date the asset is due back.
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
        Invoke-WaspAssetCheckOut -AssetTag 'LAPTOP-001' -AssigneeType Employee -AssigneeNumber 'E-100' -DueDate 2026-12-31 -WhatIf

        Previews one check-out.
    .EXAMPLE
        Import-Csv .\CheckOuts.csv | Invoke-WaspAssetCheckOut -Comment 'New starters' -WhatIf

        Previews a bulk check-out from AssetTag, AssigneeType and AssigneeNumber columns.
    .INPUTS
        System.String, or objects with matching property names.
    .OUTPUTS
        Wasp.OperationResult
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-public-asset-check-out
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.OperationResult')]
    param(
        [Parameter(Position = 0, Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('Tag')]
        [string[]]$AssetTag,

        [Parameter(Position = 1, Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateSet('Employee', 'Customer', 'Vendor')]
        [string]$AssigneeType,

        [Parameter(Position = 2, Mandatory, ValueFromPipelineByPropertyName)]
        [string]$AssigneeNumber,

        [Parameter(Position = 3, ValueFromPipelineByPropertyName)]
        [Alias('FromSiteName')]
        [string]$Site,

        [Parameter(Position = 4, ValueFromPipelineByPropertyName)]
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

        [Parameter(Position = 5, ValueFromPipelineByPropertyName)]
        [ValidateScript({ if ($_ -gt 0) { $true } else { throw 'Quantity must be greater than zero.' } })]
        [decimal]$Quantity,

        [Parameter(ValueFromPipelineByPropertyName)]
        [datetime]$DueDate,

        [Parameter(ValueFromPipelineByPropertyName)]
        [datetime]$TransactionDate,

        [Parameter(ValueFromPipelineByPropertyName)]
        [string]$Condition,

        [Parameter(Position = 6, ValueFromPipelineByPropertyName)]
        [Alias('Note')]
        [string]$Comment,

        [Parameter(Position = 7)]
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
                    DueDate = 'DueDate'
                    CheckOutDate = 'TransactionDate'
                    Condition = 'Condition'
                    Note = 'Comment'
                    RecordSource = 'ClientDeviceId'
                })
            if ($PSCmdlet.ShouldProcess($record['AssetTag'], "Check out to $AssigneeType '$AssigneeNumber'")) {
                Add-WaspBatchRecord -Batch $batch -Name $record['AssetTag'] -Body $record
            }
        }
    }

    end {
        Invoke-WaspBatch -Endpoint 'public-api/transactions/public/asset/check-out' -Batch $batch -Parameter $PSBoundParameters
    }
}
