BeforeAll {
    Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelpers.psm1') -Force
    Import-WaspTestModule
    Set-WaspTestEnvironment -Path (Join-Path $TestDrive 'config')
    Connect-WaspTestTenant
    $asset = @{
        AssetTag = 'T1'; AssetDescription = 'Laptop'; AssetSerialNumber = 'S1'; ManufacturerName = 'Contoso'; AssetModelName = 'X1'; AssetTypeNumber = 'LAP'; ConditionDescription = 'Good'
        SiteName = 'HQ'; LocationCode = 'IT'; OwnerName = 'Sam'; OwnerNumber = 'E1'; HasAttachment = $false; CustomFields = @(@{ DcfLabel = 'Asset Status'; DcfTextValue = 'In use' })
    }
}
AfterAll { Disconnect-WaspAssetCloud }

Describe 'Version 1 output' {
    It 'keeps the asset properties for <_>' -ForEach 'Get-WaspAssetByTag', 'Invoke-WaspAssetInfoSearch', 'Invoke-WaspAdvancedAssetInfoSearch' {
        $name = $_
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { New-WaspTestResponse -Data $(if ($name -eq 'Get-WaspAssetByTag') { , @(@{ Data = @($asset); Messages = @(); HasError = $false }) } else { , @($asset) }) }
        $row = 'T1' | & $name
        $row.PSObject.Properties.Name | Should -Be @('AssetTag', 'AssetDescription', 'SerialNumber', 'Manufacturer', 'Model', 'AssetType', 'Condition', 'SiteName', 'LocationCode', 'OwnerName', 'OwnerNumber', 'HasAttachment', 'AssetStatus', 'CustomFields', 'Raw')
        $row.SerialNumber | Should -Be 'S1'
        $row.AssetStatus | Should -Be 'In use'
        $row.CustomFields['Asset Status'] | Should -Be 'In use'
        $row.Raw.AssetTypeNumber | Should -Be 'LAP'
        ('T1' | & $name -Raw).BatchNumber | Should -Be 7
    }
    It 'translates operator <Old> to <New>' -ForEach @(
        @{ Old = 'Equals'; New = 'eq' }, @{ Old = 'NotEquals'; New = 'neq' }, @{ Old = 'Contains'; New = 'contains' }, @{ Old = 'StartsWith'; New = 'startswith' }, @{ Old = 'EndsWith'; New = 'endswith' }
    ) {
        $global:WaspTestBody = $null
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { $global:WaspTestBody = $JsonBody; New-WaspTestResponse -Data @() }
        Invoke-WaspAdvancedAssetInfoSearch -SearchPattern Dell -Field AssetDescription -Operator $Old -PageSize 20 -PageNumber 3
        $body = $global:WaspTestBody | ConvertFrom-Json
        Remove-Variable -Scope Global -Name WaspTestBody
        $body.Filter.operator | Should -BeExactly $New
        $body.Filter.field | Should -Be 'AssetDescription'
        $body.PageSize | Should -Be 20
        $body.PageNumber | Should -Be 3
    }
    It 'fills the assignee from the documented name fields' {
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { New-WaspTestResponse -Data @(@{ AssetTag = 'T1'; Quantity = 1; EmployeeNumber = 'E1'; EmployeeFirstName = 'Sam'; EmployeeLastName = 'Example' }) }
        $row = Get-WaspEmployeeCheckoutStatus -EmployeeNumber E1
        $row.AssigneeName | Should -Be 'Sam Example'
        $row.AssigneeNumber | Should -Be 'E1'
        $row.RequestedId | Should -Be 'E1'
    }
    It 'accepts version 1 asset objects as input for updates' {
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest {
            if ($Uri.AbsolutePath -match 'getAssetsByTags') { New-WaspTestResponse -Data @(@{ Data = @($asset); Messages = @(); HasError = $false }) }
            else { $global:WaspTestBody = $JsonBody; New-WaspTestResponse -Data @{ ResultList = @(@{ ResultCode = 0; Message = '' }); ErrorCount = 0 } }
        }
        Get-WaspAssetByTag T1 | Set-WaspAsset -AssetDescription New | Out-Null
        $body = @($global:WaspTestBody | ConvertFrom-Json)[0]
        Remove-Variable -Scope Global -Name WaspTestBody
        $body.AssetDescription | Should -Be 'New'
        $body.AssetSerialNumber | Should -Be 'S1'
    }
}

Describe 'Responses' {
    It 'warns about an empty body and rejects <Case>' -ForEach @(
        @{ Case = 'broken JSON'; Body = '{ broken'; Id = 'WaspMalformedResponse' }, @{ Case = 'a web page'; Body = '<html></html>'; Id = 'WaspUnexpectedContentType' }, @{ Case = 'other JSON'; Body = '{"a":1}'; Id = 'WaspUnexpectedResponse' }
    ) {
        $text = $Body
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { New-WaspTestResponse -Body $text }
        { Get-WaspServerType -ThrowOnError } | Should -Throw -ErrorId "$Id*"
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { New-WaspTestResponse -Body '' }
        Get-WaspServerType -WarningVariable warned -WarningAction SilentlyContinue | Out-Null
        $warned | Should -Match 'no details'
    }
    It 'reads responses larger than 2 MB' {
        $text = '{"HasError":false,"Messages":[],"Data":"' + ('x' * 3000000) + '"}'
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { New-WaspTestResponse -Body $text }
        (Get-WaspServerType -Raw).Data.Length | Should -Be 3000000
    }
    It 'rejects unusable directory records' {
        foreach ($value in 'text', 5, @{}, @{ A = '' }) { { Sync-WaspEmployee -InputObject $value -ThrowOnError -Confirm:$false } | Should -Throw }
    }
}
