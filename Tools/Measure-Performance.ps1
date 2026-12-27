<#
.SYNOPSIS
    Times common operations with synthetic data and a mocked transport. No request leaves the computer.
#>
[CmdletBinding()]
param([ValidateRange(1, 50)][int]$Repeat = 5)

$root = Split-Path $PSScriptRoot -Parent
$manifest = Join-Path $root 'Wittch.PSModule.WaspAssetCloud.psd1'
$measure = {
    param([string]$Name, [scriptblock]$Action, [int]$Repeat)
    & $Action | Out-Null
    $times = @(1..$Repeat | ForEach-Object { (Measure-Command { & $Action | Out-Null }).TotalMilliseconds } | Sort-Object)
    [pscustomobject]@{ Operation = $Name; MedianMs = [math]::Round($times[[int][math]::Floor($times.Count / 2)], 1); MinimumMs = [math]::Round($times[0], 1); MaximumMs = [math]::Round($times[-1], 1) }
}

$results = @()
$results += & $measure 'Import module' { Import-Module $manifest -Force } $Repeat

$module = Import-Module $manifest -Force -PassThru
$key = New-Object System.Security.SecureString
foreach ($character in 'benchmark-key'.ToCharArray()) { $key.AppendChar($character) }
Connect-WaspAssetCloud -BaseUrl 'https://unittest.waspassetcloud.com' -ApiKey $key | Out-Null

& $module {
    $rows = @(1..500 | ForEach-Object { [ordered]@{ AssetTag = "T$_"; AssetDescription = 'Synthetic asset'; AssetTypeNumber = 'LAP'; SiteName = 'HQ'; LocationCode = 'IT'; CustomFields = @(@{ DcfLabel = 'Asset Status'; DcfTextValue = 'In use' }) } })
    $data = ConvertTo-Json -InputObject $rows -Depth 5 -Compress
    $script:benchmarkPages = @(1..20 | ForEach-Object { '{"Data":' + $data.Replace('"T', "`"P$_-T") + ',"Messages":[],"HasError":false,"TotalRecordsLongCount":10000}' })
    $script:benchmarkSaved = '{"Data":{"ResultList":[' + ((1..500 | ForEach-Object { '{"ResultCode":0,"Message":"","HttpStatusCode":200}' }) -join ',') + '],"ErrorCount":0},"Messages":[],"HasError":false}'
    function script:Send-WaspHttpRequest {
        [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Same signature as the real function.')]
        param($Uri, $Method, $ApiKey, $JsonBody, $TimeoutSec, $OutFile)
        $body = if ($Uri.AbsolutePath -match 'search') { $script:benchmarkPages[($JsonBody | ConvertFrom-Json).PageNumber - 1] } else { $script:benchmarkSaved }
        [pscustomobject]@{ StatusCode = 200; Headers = @{}; Body = $body }
    }
}
$new = 1..5000 | ForEach-Object { [pscustomobject]@{ AssetTag = "T$_"; AssetTypeNumber = 'LAP'; SiteName = 'HQ'; LocationCode = 'IT'; AssetPdCost = '12.50' } }
$results += & $measure 'Get-WaspAsset -All, 10000 assets in 20 pages' { Get-WaspAsset -All -PageSize 500 } $Repeat
$results += & $measure 'Get-WaspAsset -First 10 of 10000' { Get-WaspAsset -First 10 -PageSize 500 } $Repeat
$results += & $measure 'New-WaspAsset, 5000 records in 10 requests' { $new | New-WaspAsset -Confirm:$false } $Repeat
Remove-Module $module
$results | Format-Table -AutoSize | Out-String -Width 120 | Write-Output
