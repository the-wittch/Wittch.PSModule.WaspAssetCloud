BeforeDiscovery {
    $root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    $inventory = [System.IO.File]::ReadAllText((Join-Path $root 'docs/api-inventory.json')) | ConvertFrom-Json
    $operations = @($inventory.operations | ForEach-Object { @{ Id = $_.id; Operation = $_ } })
    $writeCases = @($inventory.operations | Where-Object { -not $_.readOnly } | ForEach-Object { @{ Id = $_.id } })
}

BeforeAll {
    Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelpers.psm1') -Force
    Import-WaspTestModule
    Set-WaspTestEnvironment -Path (Join-Path $TestDrive 'config')
    Connect-WaspTestTenant
    $csv = Join-Path $TestDrive 'export.csv'
    $folder = Join-Path $TestDrive 'files'
    [void](New-Item -ItemType Directory -Path $folder)
    $png = Join-Path $TestDrive 'photo.png'
    [System.IO.File]::WriteAllBytes($png, [byte[]](1, 2, 3))
    $cases = . (Join-Path (Split-Path $PSScriptRoot -Parent) 'Fixtures/ContractCases.ps1')
    $inventory = Get-WaspTestInventory
    # Declared by the endpoint description or its typed model table, but missing from the JSON sample.
    $notInSample = @('Sort')
    # Modules read preference variables from the global scope.
    $global:ConfirmPreference = 'None'
}
AfterAll {
    $global:ConfirmPreference = 'High'
    Disconnect-WaspAssetCloud
}

Describe 'Case table' {
    It 'covers every documented operation and nothing else' {
        Compare-Object @($inventory.operations.id) @($cases.Keys) | Should -BeNullOrEmpty
        @($inventory.operations.id | Select-Object -Unique).Count | Should -Be 137
    }
}

Describe '<Id>' -ForEach $operations {
    BeforeAll {
        $case = $cases[$Id]
        $script:sent = $null
        $script:sample = if ($null -eq $Operation.responseSample) { '{"Data":null,"Messages":[],"HasError":false}' } else { ConvertTo-Json -InputObject $Operation.responseSample -Depth 20 -Compress }
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest {
            $script:sent += @([pscustomobject]@{ Uri = $Uri.AbsoluteUri; Method = $Method; Body = $JsonBody })
            if ($OutFile) { [System.IO.File]::WriteAllText($OutFile, "Tag,Site`nT1,HQ") }
            [pscustomobject]@{ StatusCode = 200; Headers = @{ 'content-type' = 'application/json' }; Body = $script:sample }
        }
        if (Test-Path -LiteralPath $csv) { Remove-Item -LiteralPath $csv }
        $output = @(& $case.Run 3>$null 2>&1)
        $request = @($script:sent)
    }

    It 'sends one request to the documented route' {
        $request.Count | Should -Be 1
        $request[0].Method | Should -BeExactly $Operation.method
        $path = if ($case.Path) { $case.Path } else { $Operation.path }
        $request[0].Uri | Should -BeExactly "https://unittest.waspassetcloud.com/$path"
        if ($case.Path) { $Operation.path | Should -Match '\{\w+\}' }
    }
    It 'sends the expected body' {
        if ($null -eq $case.Body) { $request[0].Body | Should -BeNullOrEmpty; return }
        $actual = ConvertTo-WaspTestText ('{"v":' + $request[0].Body + '}' | ConvertFrom-Json).v
        $actual | Should -BeExactly (ConvertTo-WaspTestText $case.Body)
    }
    It 'sends only documented fields with documented types' {
        if ($null -eq $case.Body -or $null -eq $Operation.requestSample) { return }
        Compare-WaspTestShape ('{"v":' + $request[0].Body + '}' | ConvertFrom-Json).v $Operation.requestSample -Extra $notInSample | Should -BeNullOrEmpty
    }
    It 'reads the documented response without errors' {
        @($output | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] }) | Should -BeNullOrEmpty
        $output.Count | Should -BeGreaterThan 0
        if ($case.Csv) { $output[0] | Should -BeOfType System.IO.FileInfo }
    }
}

Describe '-WhatIf on <Id>' -ForEach $writeCases {
    It 'sends nothing' {
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { throw 'A request was sent.' }
        $global:WhatIfPreference = $true
        try { & $cases[$Id].Run 2>&1 | Should -BeNullOrEmpty } finally { $global:WhatIfPreference = $false }
        Should -Invoke -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest -Times 0 -Exactly
    }
}
