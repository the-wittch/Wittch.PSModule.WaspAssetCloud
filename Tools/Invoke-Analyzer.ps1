#Requires -Modules @{ ModuleName = 'PSScriptAnalyzer'; ModuleVersion = '1.24.0' }
<#
.SYNOPSIS
    Runs PSScriptAnalyzer on the module and its tools. Fails on any finding.
#>
[CmdletBinding()]
param()

$root = Split-Path $PSScriptRoot -Parent
$settings = Join-Path $root 'PSScriptAnalyzerSettings.psd1'
$findings = foreach ($name in 'Public', 'Private', 'Tools', 'Examples', 'Wittch.PSModule.WaspAssetCloud.psm1', 'Wittch.PSModule.WaspAssetCloud.psd1') {
    $path = Join-Path $root $name
    if (Test-Path -LiteralPath $path) { Invoke-ScriptAnalyzer -Path $path -Recurse -Settings $settings }
}
if ($findings) {
    $findings | Format-Table RuleName, Severity, ScriptName, Line, Message -AutoSize -Wrap | Out-String -Width 200 | Write-Output
    throw "$(@($findings).Count) analyzer findings."
}
Write-Output 'PSScriptAnalyzer: no findings.'
