# Runs only when both variables are set. Every call is a read. Use a sandbox tenant.
BeforeDiscovery {
    $skip = -not ($env:WASP_TEST_BASE_URL -and $env:WASP_TEST_API_KEY)
}

Describe 'Live tenant, read-only' -Skip:$skip {
    BeforeAll {
        Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'Wittch.PSModule.WaspAssetCloud.psd1') -Force
        $key = New-Object System.Security.SecureString
        foreach ($character in $env:WASP_TEST_API_KEY.ToCharArray()) { $key.AppendChar($character) }
        Connect-WaspAssetCloud -BaseUrl $env:WASP_TEST_BASE_URL -ApiKey $key | Out-Null
    }
    AfterAll { Disconnect-WaspAssetCloud }

    It 'connects to AssetCloud' {
        (Test-WaspConnection).IsAssetCloud | Should -BeTrue
    }
    It 'runs <_>' -ForEach 'Get-WaspAsset', 'Get-WaspAssetType', 'Get-WaspCustomer', 'Get-WaspEmployee', 'Get-WaspLocation', 'Get-WaspPurchaseOrder', 'Get-WaspSite', 'Get-WaspTransactionHistory', 'Get-WaspVendor' {
        { & $_ -First 5 -ThrowOnError } | Should -Not -Throw
    }
    It 'returns different records on consecutive pages' {
        $rows = @(Get-WaspAsset -First 4 -PageSize 2 -SortBy AssetTag -ThrowOnError)
        @($rows.AssetTag | Select-Object -Unique).Count | Should -Be $rows.Count
    }
}
