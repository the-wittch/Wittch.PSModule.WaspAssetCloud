<#
.SYNOPSIS
    Writes docs/API-Coverage.md and docs/Command-Reference.md, or checks them with -Check.
.DESCRIPTION
    Each Yes in the coverage table is measured:
    Implemented means the command is exported and its source contains the route.
    Tested means every contract test of the operation passed in this run.
    Documented means the help of the command describes the call and links to the Wasp page.
#>
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.5.0' }
[CmdletBinding()]
param([switch]$Check)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Import-Module (Join-Path $root 'Wittch.PSModule.WaspAssetCloud.psd1') -Force
$inventory = [System.IO.File]::ReadAllText((Join-Path $root 'docs/api-inventory.json')) | ConvertFrom-Json

$configuration = New-PesterConfiguration
$configuration.Run.Path = Join-Path $root 'Tests/Contract'
$configuration.Run.PassThru = $true
$configuration.Output.Verbosity = 'None'
$tests = (Invoke-Pester -Configuration $configuration).Tests | Group-Object { $_.Block.ExpandedName } -AsHashTable -AsString

$rows = foreach ($operation in $inventory.operations) {
    $names = @($operation.command -split ',\s*')
    $implemented = $false
    $documented = $false
    foreach ($name in $names) {
        $command = Get-Command $name -Module Wittch.PSModule.WaspAssetCloud -ErrorAction SilentlyContinue
        if (-not $command) { continue }
        $source = $command.ScriptBlock.Ast.Extent.Text
        $code = $source.Substring($source.IndexOf('#>'))
        $route = ($operation.path -split '\{')[0].TrimEnd('/')
        if ($code.Contains("$route'") -or $code.Contains("$route/`$(") -or ($route -match 'checkout-status' -and $code -match "Invoke-WaspCheckoutLookup -Resource '$(($route -split '/')[1])'")) { $implemented = $true }
        if (@((Get-Help $name -Full).relatedLinks.navigationLink.uri) -contains $operation.documentationUrl) { $documented = $true }
    }
    $results = @($tests[$operation.id]) + @($tests["-WhatIf on $($operation.id)"]) | Where-Object { $_ }
    $tested = $results.Count -ge 4 -and @($results | Where-Object { $_.Result -ne 'Passed' }).Count -eq 0
    [pscustomobject]@{ Operation = $operation; Names = $names; Implemented = $implemented; Tested = $tested; Documented = $documented }
}

$total = $rows.Count
$count = @{}
foreach ($name in 'Implemented', 'Tested', 'Documented') { $count[$name] = @($rows | Where-Object { $_.$name }).Count }
$yes = { param($value) if ($value) { 'Yes' } else { 'No' } }

$lines = @(
    '# API coverage'
    ''
    "Source: [WASP AssetCloud API help]($($inventory.source)), retrieved $($inventory.retrieved)."
    'This file is written by `Tools/Update-Documentation.ps1`. CI fails when it is out of date.'
    ''
    '| | Operations | Share |'
    '|---|---|---|'
    "| Documented by Wasp | $total | 100% |"
    foreach ($name in 'Implemented', 'Tested', 'Documented') { "| $name | $($count[$name]) | $([math]::Round(100 * $count[$name] / $total, 1))% |" }
    '| Verified against a live tenant | 0 | 0% |'
    ''
    '- **Implemented**: an exported command calls the route.'
    '- **Tested**: the contract tests check the method, address, exact body, field names and types, and the documented sample response. HTTP is mocked.'
    '- **Documented**: the command help links to the Wasp page of the operation.'
    ''
    'Operations marked * are listed as obsolete by Wasp. Their commands use the replacement unless you add `-Legacy`.'
    ''
    '| Resource | Method | Endpoint | PowerShell Command | Implemented | Tested | Documented | Source |'
    '|---|---|---|---|---|---|---|---|'
    foreach ($row in $rows) {
        $operation = $row.Operation
        $star = if ($operation.obsolete) { ' *' } else { '' }
        $commandText = '`' + ($row.Names -join '`, `') + '`'
        "| $($operation.resource) | $($operation.method) | ``/$($operation.path)``$star | $commandText | $(& $yes $row.Implemented) | $(& $yes $row.Tested) | $(& $yes $row.Documented) | [Wasp]($($operation.documentationUrl)) |"
    }
)

$reference = New-Object System.Collections.Generic.List[string]
$reference.AddRange([string[]]@('# Command reference', '', 'Run `Get-Help <command> -Full` for parameters and examples. This file is written by `Tools/Update-Documentation.ps1`.'))
foreach ($folder in Get-ChildItem -LiteralPath (Join-Path $root 'Public') -Directory | Sort-Object Name) {
    $title = $folder.Name -creplace '(?<=[a-z])(?=[A-Z])', ' '
    $title = $title.Substring(0, 1) + $title.Substring(1).ToLowerInvariant()
    $reference.AddRange([string[]]@('', "## $title", '', '| Command | Purpose | Changes data |', '|---|---|---|'))
    foreach ($file in Get-ChildItem -LiteralPath $folder.FullName -Filter '*.ps1' | Sort-Object Name) {
        $writes = @($rows | Where-Object { $_.Names -contains $file.BaseName -and -not $_.Operation.readOnly }).Count -gt 0
        $reference.Add("| ``$($file.BaseName)`` | $((Get-Help $file.BaseName).Synopsis.Trim() -replace '\s+', ' ') | $(& $yes $writes) |")
    }
}

$stale = @()
foreach ($output in @(@{ Name = 'API-Coverage.md'; Lines = $lines }, @{ Name = 'Command-Reference.md'; Lines = $reference })) {
    $path = Join-Path $root "docs/$($output.Name)"
    $text = ($output.Lines -join "`n") + "`n"
    if (-not $Check) { [System.IO.File]::WriteAllText($path, $text) }
    elseif (-not (Test-Path -LiteralPath $path) -or [System.IO.File]::ReadAllText($path).Replace("`r`n", "`n") -cne $text) { $stale += $output.Name }
}
Write-Output "Documented operations: $total. Implemented: $($count.Implemented). Tested: $($count.Tested). In help: $($count.Documented)."
if ($stale) { throw "Out of date: $($stale -join ', '). Run Tools/Update-Documentation.ps1." }
if (@($count.Values | Where-Object { $_ -ne $total }).Count -gt 0) {
    throw "Not covered: $(($rows | Where-Object { -not ($_.Implemented -and $_.Tested -and $_.Documented) } | ForEach-Object { $_.Operation.id }) -join ', ')"
}
