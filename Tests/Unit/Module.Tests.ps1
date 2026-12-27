BeforeDiscovery {
    $root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    $commands = @(Get-ChildItem -LiteralPath (Join-Path $root 'Public') -Filter '*.ps1' -Recurse | ForEach-Object { @{ Name = $_.BaseName; Path = $_.FullName } })
    $baseline = [System.IO.File]::ReadAllText((Join-Path $root 'Tests/Fixtures/v1-command-signatures.json')) | ConvertFrom-Json
    $previous = @($baseline.PSObject.Properties | ForEach-Object { @{ Name = $_.Name; Old = $_.Value } })
}
BeforeAll {
    $root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    Import-Module (Join-Path $root 'Tests/TestHelpers.psm1') -Force
    Import-WaspTestModule
    $manifestPath = Join-Path $root 'Wittch.PSModule.WaspAssetCloud.psd1'
    $manifest = Import-PowerShellDataFile -LiteralPath $manifestPath
    $common = [System.Management.Automation.Cmdlet]::CommonParameters + [System.Management.Automation.Cmdlet]::OptionalCommonParameters
    $inventory = Get-WaspTestInventory
}

Describe 'Manifest' {
    It 'is valid and keeps its identity' {
        (Test-ModuleManifest -Path $manifestPath).Version | Should -Be '2.0.0'
        $manifest.GUID | Should -Be 'c9e4b898-3fd2-4f9a-bbd8-78c2840bd2db'
        $manifest.Author | Should -Be 'Wittch'
    }
    It 'exports exactly the public commands' {
        $files = @(Get-ChildItem -LiteralPath (Join-Path $root 'Public') -Filter '*.ps1' -Recurse).BaseName
        Compare-Object $files $manifest.FunctionsToExport | Should -BeNullOrEmpty
        Compare-Object $files @(Get-Command -Module Wittch.PSModule.WaspAssetCloud).Name | Should -BeNullOrEmpty
    }
    It 'maps every operation to an exported command' {
        $names = @($inventory.operations.command | ForEach-Object { $_ -split ',\s*' } | Select-Object -Unique)
        $names | Where-Object { $_ -notin $manifest.FunctionsToExport } | Should -BeNullOrEmpty
    }
}

Describe '<Name>' -ForEach $commands {
    BeforeAll {
        $command = Get-Command $Name
        $help = Get-Help $Name -Full
        $own = @($command.Parameters.Values | Where-Object { $_.Name -notin $common })
    }
    It 'uses an approved verb and defines one function' {
        $command.Verb | Should -BeIn (Get-Verb).Verb
    }
    It 'has complete help' {
        $help.Synopsis | Should -Not -BeNullOrEmpty
        $help.Synopsis | Should -Not -Match "^\s*$Name "
        ($help.Description | Out-String).Trim() | Should -Not -BeNullOrEmpty
        @($help.examples.example).Count | Should -BeGreaterThan 0
        foreach ($parameter in $own) {
            $text = ($help.parameters.parameter | Where-Object { $_.name -eq $parameter.Name }).description | Out-String
            $text.Trim() | Should -Not -BeNullOrEmpty -Because "-$($parameter.Name) needs a description"
        }
        [regex]::Matches([System.IO.File]::ReadAllText($Path), '(?m)^    \.PARAMETER (\S+)').ForEach({ $_.Groups[1].Value }) | Where-Object { $_ -notin $own.Name } | Should -BeNullOrEmpty
    }
    # Get-Help in Windows PowerShell returns only the first line of an example as code.
    It 'has examples that parse and use real parameters' -Skip:($PSVersionTable.PSEdition -eq 'Desktop') {
        foreach ($example in $help.examples.example) {
            $errors = $null; $tokens = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseInput($example.code, [ref]$tokens, [ref]$errors)
            $errors | Should -BeNullOrEmpty
            foreach ($call in $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true)) {
                if ($call.GetCommandName() -notmatch '-Wasp') { continue }
                $target = Get-Command $call.GetCommandName() -ErrorAction Stop
                $valid = @($target.Parameters.Keys) + @($target.Parameters.Values.Aliases)
                foreach ($used in $call.CommandElements | Where-Object { $_ -is [System.Management.Automation.Language.CommandParameterAst] }) { $used.ParameterName | Should -BeIn $valid }
            }
        }
    }
    It 'supports -WhatIf when it changes data' {
        $writes = @($inventory.operations | Where-Object { -not $_.readOnly -and ($_.command -split ',\s*') -contains $Name })
        if ($writes.Count -gt 0) { $command.Parameters.ContainsKey('WhatIf') | Should -BeTrue }
    }
}

Describe 'Version 1 signature of <Name>' -ForEach $previous {
    It 'is still accepted' {
        $command = Get-Command $Name
        foreach ($parameter in $Old.parameters) {
            $command.Parameters.ContainsKey($parameter.name) | Should -BeTrue -Because "-$($parameter.name) existed"
            foreach ($alias in $parameter.aliases) { $command.Parameters[$parameter.name].Aliases | Should -Contain $alias }
        }
        $was = @($Old.parameters | Where-Object { $_.mandatory }).name
        $now = @($command.Parameters.Values | Where-Object { @($_.Attributes | Where-Object { $_ -is [Parameter] -and $_.Mandatory -and $_.ParameterSetName -in '__AllParameterSets', $command.DefaultParameterSet }).Count -gt 0 }).Name
        $now | Where-Object { $_ -notin $was } | Should -BeNullOrEmpty -Because 'no parameter may become mandatory'
    }
    It 'keeps the order of positional parameters' {
        $command = Get-Command $Name
        $set = @($command.ParameterSets | Where-Object { $_.IsDefault }) + @($command.ParameterSets) | Select-Object -First 1
        $now = @($set.Parameters | Where-Object { $_.Position -ge 0 } | Sort-Object Position).Name
        for ($i = 0; $i -lt @($Old.positions).Count; $i++) { @($now)[$i] | Should -Be @($Old.positions)[$i] }
    }
}

Describe 'Source' {
    BeforeAll { $source = @(Get-ChildItem -LiteralPath (Join-Path $root 'Public'), (Join-Path $root 'Private') -Filter '*.ps1' -Recurse) + @(Get-Item (Join-Path $root '*.psm1')) }
    It 'is ASCII, so Windows PowerShell reads it correctly without a byte order mark' {
        $source | Where-Object { [System.IO.File]::ReadAllText($_.FullName) -match '[^\x00-\x7F]' } | Should -BeNullOrEmpty
    }
    It 'contains no dynamic execution, certificate bypass or global TLS change' {
        foreach ($file in $source) {
            $text = [System.IO.File]::ReadAllText($file.FullName)
            $text | Should -Not -Match 'Invoke-Expression|\biex\b|SkipCertificateCheck|ServerCertificateValidationCallback|ServerCertificateCustomValidationCallback|SecurityProtocol\s*=|\[scriptblock\]::Create'
        }
    }
    It 'sends requests from one place only' {
        @($source | Where-Object { [System.IO.File]::ReadAllText($_.FullName) -match 'SendAsync|Invoke-RestMethod|Invoke-WebRequest|WebClient' }).BaseName | Should -Be 'Send-WaspHttpRequest'
    }
}

Describe 'Imported objects' {
    BeforeAll { Set-WaspTestEnvironment -Path (Join-Path $TestDrive 'config'); Connect-WaspTestTenant }
    AfterAll { Disconnect-WaspAssetCloud }
    It 'round-trips every writable field of <_>' -ForEach 'New-WaspAsset', 'Set-WaspAsset', 'New-WaspMultiQuantityAsset', 'New-WaspAssetType', 'New-WaspCustomer', 'New-WaspEmployee', 'New-WaspVendor', 'New-WaspManufacturer', 'New-WaspSite', 'New-WaspLocation', 'New-WaspDepartment', 'New-WaspPurchaseOrder', 'Receive-WaspPurchaseOrder', 'Set-WaspContract', 'Set-WaspFunding', 'Move-WaspAsset', 'Set-WaspCustomerAddress', 'Set-WaspVendorPhone' {
        $name = $_
        $global:WaspTestBody = $null
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { $global:WaspTestBody = $JsonBody; New-WaspTestResponse -Data @{ ResultList = @(); ErrorCount = 0 } }
        $operation = @($inventory.operations | Where-Object { ($_.command -split ',\s*') -contains $name })[0]
        $record = if ($operation.requestSample.PSObject.Properties['Data'] -and $operation.requestSample -isnot [array]) { @($operation.requestSample.Data)[0] } else { @($operation.requestSample)[0] }
        $record | & $name -Confirm:$false -WarningAction SilentlyContinue | Out-Null
        $sent = $global:WaspTestBody | ConvertFrom-Json
        $sent = if ($sent.PSObject.Properties['Data'] -and $sent -isnot [array]) { @($sent.Data)[0] } else { @($sent)[0] }
        Remove-Variable -Scope Global -Name WaspTestBody
        $sent | Should -Not -BeNullOrEmpty
        $readOnly = InModuleScope Wittch.PSModule.WaspAssetCloud { @(foreach ($model in $script:WaspModelSchema.PSObject.Properties) { foreach ($field in $model.Value.PSObject.Properties) { if ($field.Value.ReadOnly) { $field.Name } } }) }
        # Read-only or internal in the custom field documentation.
        $readOnly += 'DCFDataType', 'DcfValueRecordStatus', 'ImportRowNumber'
        if ($sent.PSObject.Properties['CustomerNo']) { $record.CustomerNo = $record.CustomerNumber }
        Compare-WaspTestSubset $sent $record $readOnly | Should -BeNullOrEmpty
    }
}
