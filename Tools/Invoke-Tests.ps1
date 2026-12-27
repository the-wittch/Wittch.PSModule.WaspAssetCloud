#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.5.0' }
<#
.SYNOPSIS
    Runs the unit and contract tests. They use no network, tenant or real credentials.
.PARAMETER Coverage
    Measure code coverage and fail below -MinimumCoverage.
.PARAMETER MinimumCoverage
    Required percentage of executed commands.
.PARAMETER OutputPath
    Folder for the test result and coverage files.
#>
[CmdletBinding()]
param(
    [switch]$Coverage,
    [ValidateRange(0, 100)][int]$MinimumCoverage = 90,
    [string]$OutputPath
)

$root = Split-Path $PSScriptRoot -Parent
$configuration = New-PesterConfiguration
$configuration.Run.Path = @((Join-Path $root 'Tests/Unit'), (Join-Path $root 'Tests/Contract'))
$configuration.Run.PassThru = $true
$configuration.Output.Verbosity = 'Normal'
if ($OutputPath) {
    [void](New-Item -ItemType Directory -Path $OutputPath -Force)
    $configuration.TestResult.Enabled = $true
    $configuration.TestResult.OutputPath = Join-Path $OutputPath 'test-results.xml'
}
if ($Coverage) {
    $configuration.CodeCoverage.Enabled = $true
    $configuration.CodeCoverage.Path = @((Join-Path $root 'Public'), (Join-Path $root 'Private'), (Join-Path $root 'Wittch.PSModule.WaspAssetCloud.psm1'))
    $configuration.CodeCoverage.OutputPath = Join-Path $(if ($OutputPath) { $OutputPath } else { [System.IO.Path]::GetTempPath() }) 'coverage.xml'
}

Remove-Module Wittch.PSModule.WaspAssetCloud -ErrorAction SilentlyContinue
$result = Invoke-Pester -Configuration $configuration
if ($result.Result -ne 'Passed') { throw "$($result.FailedCount) tests failed." }
if ($Coverage) {
    $percent = [math]::Round($result.CodeCoverage.CoveragePercent, 1)
    Write-Output "Code coverage: $percent% of $($result.CodeCoverage.CommandsAnalyzedCount) commands."
    $result.CodeCoverage.CommandsMissed | Group-Object File | Sort-Object Count -Descending | Select-Object -First 15 | ForEach-Object { Write-Output ('  {0,3} missed in {1}: line {2}' -f $_.Count, (Split-Path $_.Name -Leaf), ((@($_.Group.Line) | Select-Object -Unique) -join ', ')) }
    if ($percent -lt $MinimumCoverage) { throw "Coverage is below $MinimumCoverage%." }
}
