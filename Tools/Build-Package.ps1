<#
.SYNOPSIS
    Copies the files users need to a clean folder and checks that the copy imports. Publishes nothing.
#>
[CmdletBinding()]
param([string]$OutputPath = (Join-Path (Split-Path $PSScriptRoot -Parent) 'out'))

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$name = 'Wittch.PSModule.WaspAssetCloud'
$manifest = Test-ModuleManifest -Path (Join-Path $root "$name.psd1")
$target = Join-Path (Join-Path $OutputPath $name) $manifest.Version
if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
[void](New-Item -ItemType Directory -Path $target -Force)
foreach ($item in "$name.psd1", "$name.psm1", 'LICENSE', 'README.md', 'CHANGELOG.md', 'Public', 'Private', 'Data', 'Formats') {
    Copy-Item -LiteralPath (Join-Path $root $item) -Destination $target -Recurse
}

$session = [powershell]::Create()
try {
    [void]$session.AddScript('param($Path) $ErrorActionPreference = "Stop"; (Import-Module $Path -PassThru).ExportedFunctions.Count').AddArgument((Join-Path $target "$name.psd1"))
    $exported = $session.Invoke()[0]
}
finally { $session.Dispose() }
if ($exported -ne $manifest.ExportedFunctions.Count) { throw "The package exports $exported commands instead of $($manifest.ExportedFunctions.Count)." }
$archive = Join-Path $OutputPath "$name.$($manifest.Version).zip"
Compress-Archive -Path (Join-Path $target '*') -DestinationPath $archive -Force
Write-Output "Built $archive with $exported commands."
