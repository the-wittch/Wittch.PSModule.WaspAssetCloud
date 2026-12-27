<#
.SYNOPSIS
    Creates assets from a CSV file. Previews by default; add -Apply to create them.
.DESCRIPTION
    Column names must match the parameters of New-WaspAsset, for example AssetTag, AssetTypeNumber,
    SiteName and LocationCode. Failed rows are written to a second file so they can be corrected.
.EXAMPLE
    ./Import-Asset.ps1 -Path ./new-assets.csv
.EXAMPLE
    ./Import-Asset.ps1 -Path ./new-assets.csv -Apply
#>
#Requires -Modules Wittch.PSModule.WaspAssetCloud
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Path,
    [switch]$Apply
)

$rows = Import-Csv -LiteralPath $Path
if (-not $Apply) {
    $rows | New-WaspAsset -WhatIf
    return
}

$results = @($rows | New-WaspAsset -Confirm:$false)
$failed = @($results | Where-Object { -not $_.Success })
Write-Output "$($results.Count - $failed.Count) created, $($failed.Count) failed."
if ($failed) { $failed | Export-Csv -LiteralPath "$Path.failed.csv" -NoTypeInformation -Encoding UTF8 }
