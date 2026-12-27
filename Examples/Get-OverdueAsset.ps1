<#
.SYNOPSIS
    Lists checked-out assets of the given employees that are past their due date.
.EXAMPLE
    'E-100', 'E-101' | ./Get-OverdueAsset.ps1
#>
#Requires -Modules Wittch.PSModule.WaspAssetCloud
[CmdletBinding()]
param(
    [Parameter(Mandatory, ValueFromPipeline)][string]$EmployeeNumber
)

process {
    Get-WaspEmployeeCheckoutStatus -EmployeeNumber $EmployeeNumber |
        Where-Object { $_.DueDate -and [datetime]$_.DueDate -lt (Get-Date) } |
        Select-Object AssigneeNumber, AssigneeName, AssetTag, AssetDescription, DueDate
}
