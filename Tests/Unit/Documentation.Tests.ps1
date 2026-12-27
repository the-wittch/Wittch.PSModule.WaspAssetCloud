BeforeDiscovery {
    $root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    $pages = @(Get-ChildItem -LiteralPath $root, (Join-Path $root 'docs') -Filter '*.md' -File | ForEach-Object { @{ Name = $_.Name; Path = $_.FullName } })
}
BeforeAll {
    $root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    Import-Module (Join-Path $root 'Tests/TestHelpers.psm1') -Force
    Import-WaspTestModule
}

Describe '<Name>' -ForEach $pages {
    BeforeAll { $text = [System.IO.File]::ReadAllText($Path) }
    It 'has working relative links' {
        foreach ($match in [regex]::Matches($text, '\]\((?!https?:|#)([^)#]+)')) {
            Test-Path -LiteralPath (Join-Path (Split-Path $Path) $match.Groups[1].Value) | Should -BeTrue -Because $match.Groups[1].Value
        }
    }
    It 'uses real commands and parameters' {
        foreach ($block in [regex]::Matches($text, '(?s)```powershell\r?\n(.*?)```')) {
            $errors = $null; $tokens = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseInput($block.Groups[1].Value.Replace('...', ''), [ref]$tokens, [ref]$errors)
            $errors | Should -BeNullOrEmpty
            foreach ($call in $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true)) {
                if ($call.GetCommandName() -notmatch '-Wasp') { continue }
                $command = Get-Command $call.GetCommandName() -ErrorAction Stop
                $valid = @($command.Parameters.Keys) + @($command.Parameters.Values.Aliases)
                $call.CommandElements | Where-Object { $_ -is [System.Management.Automation.Language.CommandParameterAst] } | ForEach-Object { $_.ParameterName | Should -BeIn $valid }
            }
        }
        foreach ($match in [regex]::Matches($text, '`((?:Get|Set|New|Find|Remove|Invoke|Add|Export|Save|Move|Restore|Sync|Update|Test|Connect|Disconnect|Receive|Register)-Wasp\w+)')) {
            if ($match.Groups[1].Value -ne 'Invoke-WaspApi') { Get-Command $match.Groups[1].Value -ErrorAction Stop | Should -Not -BeNullOrEmpty }
        }
    }
}
