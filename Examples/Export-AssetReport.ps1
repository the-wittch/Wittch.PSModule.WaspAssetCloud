<#
.SYNOPSIS
    Saves the assets of one site to a CSV file.
.EXAMPLE
    ./Export-AssetReport.ps1 -SiteName 'Head Office' -Path ./assets.csv
#>
#Requires -Modules Wittch.PSModule.WaspAssetCloud
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$SiteName,
    [Parameter(Mandatory)][string]$Path
)

Get-WaspAsset -Filter (New-WaspFilter SiteName eq $SiteName) -SortBy AssetTag -All -ThrowOnError |
    Select-Object AssetTag, AssetDescription, AssetTypeNumber, LocationCode, AssetIsCheckedOut |
    Export-Csv -LiteralPath $Path -NoTypeInformation -Encoding UTF8
