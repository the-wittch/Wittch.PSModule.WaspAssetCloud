BeforeAll {
    Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelpers.psm1') -Force
    Import-WaspTestModule
    $global:ConfirmPreference = 'None'
    $secret = 'unit-test-key-0002'
    function New-TestKey { param([string]$Text = $secret) $key = New-Object System.Security.SecureString; foreach ($c in $Text.ToCharArray()) { $key.AppendChar($c) }; $key }
    function Get-ContextKey { InModuleScope Wittch.PSModule.WaspAssetCloud { ConvertFrom-WaspSecureString -SecureString (Get-WaspContext).ApiKey } }
    function Get-DataFile { param([string]$Name) Join-Path (Get-WaspConfig).DataPath $Name }
    function New-DataFile { param([string]$Name, [string]$Text) [void](New-Item -ItemType Directory -Force -Path (Get-WaspConfig).DataPath); [IO.File]::WriteAllText((Get-DataFile $Name), $Text) }

    $global:WaspTestVault = @{}
    function global:Get-Secret { param($Vault, $Name, $ErrorAction) if (-not $global:WaspTestVault.ContainsKey("$Vault/$Name")) { throw 'missing secret detail' }; $global:WaspTestVault["$Vault/$Name"] }
    function global:Set-Secret { param($Vault, $Name, $SecureStringSecret, $ErrorAction) $global:WaspTestVault["$Vault/$Name"] = $SecureStringSecret }
    function global:Remove-Secret { param($Vault, $Name, $ErrorAction) $global:WaspTestVault.Remove("$Vault/$Name") }
}
AfterAll {
    Remove-Item function:Get-Secret, function:Set-Secret, function:Remove-Secret -ErrorAction SilentlyContinue
    Remove-Variable -Scope Global -Name WaspTestVault
    Set-WaspTestEnvironment -Path (Join-Path $TestDrive 'config')
    $global:ConfirmPreference = 'High'
}

Describe 'Configuration' {
    BeforeEach {
        Set-WaspTestEnvironment -Path (Join-Path $TestDrive ([guid]::NewGuid().ToString('N')))
        Disconnect-WaspAssetCloud
        $global:WaspTestVault.Clear()
    }

    Context 'Session' {
        It 'keeps the key in memory only' {
            $connection = Connect-WaspAssetCloud -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey) -TimeoutSec 5 -MaximumRetryCount 0
            $connection.SessionOnly | Should -BeTrue
            Test-Path -LiteralPath (Get-WaspConfig).DataPath | Should -BeFalse
            Get-ContextKey | Should -BeExactly $secret
            (Get-WaspConfig).TimeoutSec | Should -Be 5
            "$($connection | Out-String)$(Get-WaspConfig | Out-String)" | Should -Not -Match $secret
        }
        It 'forgets the connection' {
            Connect-WaspAssetCloud -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey) | Out-Null
            Disconnect-WaspAssetCloud
            { Get-WaspServerType } | Should -Throw '*not configured*'
        }
        It 'needs a tenant and a key' {
            { Connect-WaspAssetCloud -ApiKey (New-TestKey) } | Should -Throw '*BaseUrl*'
            { Connect-WaspAssetCloud -BaseUrl 'https://contoso.waspassetcloud.com' } | Should -Throw '*No API key*'
        }
        It 'takes precedence over the environment' {
            $env:WASP_API_KEY = 'other-key'; $env:WASP_BASE_URL = 'https://other.waspassetcloud.com'
            Connect-WaspAssetCloud -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey) | Out-Null
            Get-ContextKey | Should -BeExactly $secret
            (Get-WaspConfig).BaseUrl | Should -Be 'https://contoso.waspassetcloud.com'
        }
    }

    Context 'Environment' {
        It 'uses both variables' {
            $env:WASP_API_KEY = $secret; $env:WASP_BASE_URL = 'https://contoso.waspassetcloud.com/'
            Get-ContextKey | Should -BeExactly $secret
            $config = Get-WaspConfig
            $config.BaseUrl | Should -Be 'https://contoso.waspassetcloud.com'
            $config.ApiKeySource | Should -Match 'Environment'
        }
        It 'does not trust an unknown host from the environment' {
            $env:WASP_API_KEY = $secret; $env:WASP_BASE_URL = 'https://evil.test'
            { Get-WaspServerType } | Should -Throw '*evil.test*'
        }
        It 'accepts the saved on-premise host, but no other' {
            Set-WaspConfig -BaseUrl 'https://assets.contoso.test' -AllowCustomHost
            $env:WASP_API_KEY = $secret; $env:WASP_BASE_URL = 'https://assets.contoso.test'
            Get-ContextKey | Should -BeExactly $secret
            $env:WASP_BASE_URL = 'https://other.contoso.test'
            { Get-WaspServerType } | Should -Throw '*other.contoso.test*'
        }
    }

    Context 'Settings file' {
        It 'saves, merges and removes settings' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -PageSize 50
            Set-WaspConfig -TimeoutSec 30
            $config = Get-WaspConfig
            $config.BaseUrl | Should -Be 'https://contoso.waspassetcloud.com'
            $config.PageSize | Should -Be 50
            $config.TimeoutSec | Should -Be 30
            Remove-WaspConfig -BaseUrl
            (Get-WaspConfig).BaseUrl | Should -BeNullOrEmpty
        }
        It 'validates before writing' {
            { Set-WaspConfig } | Should -Throw '*Nothing to save*'
            { Set-WaspConfig -BaseUrl 'http://contoso.waspassetcloud.com' } | Should -Throw '*HTTPS*'
            { Set-WaspConfig -AllowCustomHost } | Should -Throw
            { Set-WaspConfig -SecretName x -BaseUrl 'https://contoso.waspassetcloud.com' } | Should -Throw '*SecretVault*'
            { Set-WaspConfig -ApiKey (New-TestKey) -SecretVault V } | Should -Throw '*BaseUrl*'
            Test-Path -LiteralPath (Get-DataFile 'settings.json') | Should -BeFalse
        }
        It 'reports a damaged file and can remove it' {
            New-DataFile 'settings.json' '{ broken'
            { Get-WaspServerType } | Should -Throw '*corrupted*'
            Get-WaspConfig -ErrorAction SilentlyContinue -ErrorVariable problem | Out-Null
            $problem.Count | Should -BeGreaterThan 0
            Remove-WaspConfig
            Test-Path -LiteralPath (Get-DataFile 'settings.json') | Should -BeFalse
        }
        It 'falls back to the default for edited values out of range' {
            New-DataFile 'settings.json' '{"BaseUrl":"https://contoso.waspassetcloud.com","TimeoutSec":99999}'
            (Get-WaspConfig -WarningVariable warned -WarningAction SilentlyContinue).TimeoutSec | Should -Be 60
        }
        It 'refuses an edited file that points to HTTP' {
            New-DataFile 'settings.json' '{"BaseUrl":"http://contoso.waspassetcloud.com"}'
            $env:WASP_API_KEY = $secret
            { Get-WaspServerType } | Should -Throw '*HTTPS*'
        }
        It 'writes nothing with -WhatIf' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -WhatIf
            Test-Path -LiteralPath (Get-DataFile 'settings.json') | Should -BeFalse
        }
    }

    Context 'Encrypted key file' {
        BeforeEach { Mock -ModuleName Wittch.PSModule.WaspAssetCloud Test-WaspWindowsPlatform { $true } }
        It 'saves and reads the key for its tenant' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey)
            Get-ContextKey | Should -BeExactly $secret
            [IO.File]::ReadAllText((Get-DataFile 'credential.json')) | Should -Not -Match $secret
            (Get-WaspConfig).ApiKeyTenant | Should -Be 'contoso.waspassetcloud.com'
        }
        It 'does not use the key for another tenant' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey)
            Set-WaspConfig -BaseUrl 'https://fabrikam.waspassetcloud.com' -WarningVariable warned -WarningAction SilentlyContinue
            $warned | Should -Match 'contoso'
            { Get-WaspServerType } | Should -Throw '*belongs to*contoso*'
        }
        It 'warns about plain-text keys but accepts them' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey $secret -WarningVariable warned -WarningAction SilentlyContinue
            "$warned" | Should -Match 'plain text'
            "$warned" | Should -Not -Match $secret
        }
        It 'explains a damaged key file' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com'
            New-DataFile 'credential.json' '{"Tenant":"contoso.waspassetcloud.com","ProtectedKey":"zz"}'
            { Get-WaspServerType } | Should -Throw '*could not be decrypted*'
            New-DataFile 'credential.json' '{}'
            { Get-WaspServerType } | Should -Throw '*corrupted*'
        }
        It 'still reads a version 1 key and migrates it' {
            New-DataFile 'settings.json' '{"BaseUrl":"https://contoso.waspassetcloud.com"}'
            New-DataFile 'ApiKey.secure' (ConvertFrom-SecureString -SecureString (New-TestKey))
            $env:WASP_BASE_URL = 'https://fabrikam.waspassetcloud.com'
            { Get-WaspServerType } | Should -Throw '*belongs to*'
            $env:WASP_BASE_URL = $null
            Get-ContextKey 3>$null | Should -BeExactly $secret
            Set-WaspConfig -MigrateApiKey
            Test-Path -LiteralPath (Get-DataFile 'ApiKey.secure') | Should -BeFalse
            Get-ContextKey | Should -BeExactly $secret
        }
        It 'does not guess the tenant of a version 1 key' {
            New-DataFile 'ApiKey.secure' (ConvertFrom-SecureString -SecureString (New-TestKey))
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -WarningAction SilentlyContinue
            { Get-WaspServerType } | Should -Throw '*not linked*'
        }
        It 'removes only the key with -ApiKey' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey)
            Remove-WaspConfig -ApiKey
            $config = Get-WaspConfig
            $config.ApiKeyConfigured | Should -BeFalse
            $config.BaseUrl | Should -Be 'https://contoso.waspassetcloud.com'
        }
    }

    Context 'Linux and macOS' {
        BeforeEach { Mock -ModuleName Wittch.PSModule.WaspAssetCloud Test-WaspWindowsPlatform { $false } }
        It 'never writes the key to a file' {
            { Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey) } | Should -Throw '*vault*'
            Test-Path -LiteralPath (Get-DataFile 'credential.json') | Should -BeFalse
        }
        It 'does not use a plaintext version 1 file, but can move it to a vault' {
            New-DataFile 'settings.json' '{"BaseUrl":"https://contoso.waspassetcloud.com"}'
            New-DataFile 'ApiKey.secure' $secret
            { Get-WaspServerType } | Should -Throw '*plaintext*'
            Set-WaspConfig -MigrateApiKey -SecretVault V
            Test-Path -LiteralPath (Get-DataFile 'ApiKey.secure') | Should -BeFalse
            Get-ContextKey | Should -BeExactly $secret
        }
    }

    Context 'Secret vault' {
        It 'stores, reads and removes the secret' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey) -SecretVault V
            $global:WaspTestVault.Keys | Should -Be 'V/WaspAssetCloud-contoso.waspassetcloud.com'
            Get-ContextKey | Should -BeExactly $secret
            [IO.File]::ReadAllText((Get-DataFile 'settings.json')) | Should -Not -Match $secret
            Remove-WaspConfig -IncludeVaultSecret
            $global:WaspTestVault.Count | Should -Be 0
        }
        It 'does not use the secret for another tenant' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey) -SecretVault V
            Set-WaspConfig -BaseUrl 'https://fabrikam.waspassetcloud.com' -WarningAction SilentlyContinue
            { Get-WaspServerType } | Should -Throw '*belongs to*'
        }
        It 'explains a missing secret without repeating the vault error' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -SecretVault V -SecretName none
            $message = try { Get-WaspServerType } catch { $_.Exception.Message }
            $message | Should -Match 'Unlock the vault'
            $message | Should -Not -Match 'missing secret detail'
        }
        It 'keeps the vault secret when only the reference is removed' {
            Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey) -SecretVault V
            Remove-WaspConfig -ApiKey
            $global:WaspTestVault.Count | Should -Be 1
            (Get-WaspConfig).ApiKeyConfigured | Should -BeFalse
        }
        It 'says what to install when SecretManagement is missing' {
            Mock -ModuleName Wittch.PSModule.WaspAssetCloud Get-Command { }
            { Set-WaspConfig -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey) -SecretVault V } | Should -Throw '*Install-Module*'
        }
    }

    Context 'Connection test' {
        BeforeEach { Connect-WaspAssetCloud -BaseUrl 'https://contoso.waspassetcloud.com' -ApiKey (New-TestKey) | Out-Null }
        It 'reports success' {
            Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { New-WaspTestResponse -Data 'MobileAsset' }
            $test = Test-WaspConnection
            $test.Connected | Should -BeTrue
            $test.IsAssetCloud | Should -BeTrue
            Test-WaspConnection -Quiet | Should -BeTrue
        }
        It 'recognizes InventoryCloud' {
            Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { New-WaspTestResponse -Data 'InventoryControl' }
            (Test-WaspConnection).IsAssetCloud | Should -BeFalse
            Test-WaspConnection -Quiet | Should -BeFalse
        }
        It 'reports failure in the result' {
            Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { New-WaspTestResponse -StatusCode 401 -Body '' }
            $test = Test-WaspConnection
            $test.Connected | Should -BeFalse
            $test.ErrorId | Should -Be 'WaspAuthenticationFailed'
            Disconnect-WaspAssetCloud
            (Test-WaspConnection).ErrorId | Should -Be 'WaspConfiguration'
        }
    }
}
