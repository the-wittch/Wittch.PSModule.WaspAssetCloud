function Register-WaspRfScan {
    <#
    .SYNOPSIS
        Stages an RF-scanned check-out or check-in for later processing.
    .DESCRIPTION
        Calls POST public-api/transactions/rfscan. The data is held for 24 hours under the transaction
        identifier and direction; sending the same identifier again replaces it. This does not check
        assets in or out, and AssetCloud does not validate the identifiers at this point.
    .PARAMETER TransactionIdentifier
        Identifier under which the check-in or check-out process finds the data.
    .PARAMETER Direction
        CheckOut or CheckIn.
    .PARAMETER UserIdentifier
        Scanned identifier of the employee, customer or vendor.
    .PARAMETER AssetIdentifier
        Scanned identifiers of the assets.
    .PARAMETER VerifyQualification
        Verify that the person checking out is qualified to use the equipment.
    .PARAMETER VerifyAssetOwner
        Verify that the person is the assigned owner of the equipment.
    .PARAMETER VerifyMaintenanceNotOverdue
        Verify that maintenance is not overdue.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Register-WaspRfScan -TransactionIdentifier 'GATE-1-0001' -Direction CheckOut -UserIdentifier 'E-100' -AssetIdentifier 'LAPTOP-001' -WhatIf

        Previews staging one scan.
    .INPUTS
        None
    .OUTPUTS
        System.String. The value returned by the service.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-rfscan
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$TransactionIdentifier,

        [Parameter(Mandatory)]
        [ValidateSet('CheckOut', 'CheckIn')]
        [string]$Direction,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$UserIdentifier,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string[]]$AssetIdentifier,

        [switch]$VerifyQualification,

        [switch]$VerifyAssetOwner,

        [switch]$VerifyMaintenanceNotOverdue,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    if (-not $PSCmdlet.ShouldProcess($TransactionIdentifier, "Stage RF scan for $Direction")) { return }
    $body = [ordered]@{
        IsCheckout                  = $Direction -eq 'CheckOut'
        IsCheckin                   = $Direction -eq 'CheckIn'
        TransactionIdentifier       = $TransactionIdentifier
        UserIdentifier              = $UserIdentifier
        AssetIdentifiers            = @($AssetIdentifier)
        VerifyQualification         = [bool]$VerifyQualification
        VerifyAssetOwner            = [bool]$VerifyAssetOwner
        VerifyMaintenanceNotOverdue = [bool]$VerifyMaintenanceNotOverdue
    }
    $response = Invoke-WaspApi -Endpoint 'public-api/transactions/rfscan' -Method POST -Body $body -ThrowOnError:$ThrowOnError
    if ($Raw) { return $response }
    if ($response -and $response.HasError -ne $true) { Get-WaspResponseData -Response $response }
}
