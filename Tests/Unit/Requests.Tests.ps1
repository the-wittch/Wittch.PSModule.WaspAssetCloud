BeforeAll {
    Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelpers.psm1') -Force
    Import-WaspTestModule
    Set-WaspTestEnvironment -Path (Join-Path $TestDrive 'config')
    Connect-WaspTestTenant
    $global:ConfirmPreference = 'None'
    function Set-Reply {
        param([scriptblock]$Script)
        $global:WaspTestReply = $Script
        $global:WaspTestCalls = New-Object System.Collections.ArrayList
        $global:WaspTestDelays = New-Object System.Collections.ArrayList
    }
    Mock -ModuleName Wittch.PSModule.WaspAssetCloud Wait-WaspDelay { [void]$global:WaspTestDelays.Add($Seconds) }
    Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest {
        [void]$global:WaspTestCalls.Add([pscustomobject]@{ Uri = $Uri; Method = $Method; Body = $JsonBody; TimeoutSec = $TimeoutSec })
        & $global:WaspTestReply $global:WaspTestCalls.Count ($JsonBody | ConvertFrom-Json)
    }
}
AfterAll {
    Disconnect-WaspAssetCloud
    $global:ConfirmPreference = 'High'
    Remove-Variable -Scope Global -Name WaspTestReply, WaspTestCalls, WaspTestDelays -ErrorAction SilentlyContinue
}

Describe 'HTTP errors' {
    It 'reports <Status> as <Id>' -ForEach @(
        @{ Status = 400; Id = 'WaspBadRequest' }, @{ Status = 401; Id = 'WaspAuthenticationFailed' }, @{ Status = 403; Id = 'WaspPermissionDenied' }, @{ Status = 404; Id = 'WaspNotFound' }
        @{ Status = 405; Id = 'WaspMethodNotAllowed' }, @{ Status = 409; Id = 'WaspConflict' }, @{ Status = 413; Id = 'WaspPayloadTooLarge' }, @{ Status = 418; Id = 'WaspHttpError' }
        @{ Status = 422; Id = 'WaspValidationFailed' }, @{ Status = 302; Id = 'WaspRedirectBlocked' }, @{ Status = 500; Id = 'WaspServerError' }
    ) {
        $status = $Status
        Set-Reply { New-WaspTestResponse -StatusCode $status -Body '{"Message":"Token unit-test-key-0001 refused"}' -Headers @{ 'x-request-id' = 'abc-1' } }
        $output = Get-WaspAsset -AssetTag T1 -ErrorVariable problem -ErrorAction SilentlyContinue
        $output | Should -BeNullOrEmpty
        $problem[-1].FullyQualifiedErrorId | Should -BeLike "$Id*"
        $problem[-1].TargetObject.StatusCode | Should -Be $Status
        $problem[-1].TargetObject.CorrelationId | Should -Be 'abc-1'
        "$($problem | Out-String)" | Should -Not -Match 'unit-test-key-0001'
        $global:WaspTestCalls.Count | Should -Be 1
    }
    It 'does not show HTML error pages' {
        Set-Reply { New-WaspTestResponse -StatusCode 500 -Body '<html>stack trace</html>' }
        Get-WaspAsset -AssetTag T1 -ErrorVariable problem -ErrorAction SilentlyContinue
        $problem[-1].Exception.Message | Should -Not -Match 'stack trace'
    }
    It 'terminates with -ThrowOnError' {
        Set-Reply { New-WaspTestResponse -StatusCode 401 -Body '' }
        { Get-WaspAsset -AssetTag T1 -ThrowOnError } | Should -Throw -ErrorId 'WaspAuthenticationFailed*'
    }
    It 'rejects a 200 response that is not JSON' {
        Set-Reply { New-WaspTestResponse -Body '<html>sign in</html>' }
        Get-WaspAsset -AssetTag T1 -ErrorVariable problem -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        $problem.Count | Should -BeGreaterThan 0
    }
    It 'classifies <Name>' -ForEach @(
        @{ Name = 'timeouts'; Exception = [System.TimeoutException]::new('t'); Id = 'WaspTimeout' }
        @{ Name = 'DNS failures'; Exception = [System.Net.Sockets.SocketException]::new(11001); Id = 'WaspDnsFailure' }
        @{ Name = 'refused connections'; Exception = [System.Net.Sockets.SocketException]::new(10061); Id = 'WaspConnectionFailure' }
        @{ Name = 'certificate failures'; Exception = [System.Security.Authentication.AuthenticationException]::new('c'); Id = 'WaspCertificateFailure' }
        @{ Name = 'other failures'; Exception = [System.IO.IOException]::new('unit-test-key-0001 broken'); Id = 'WaspConnectionInterrupted' }
    ) {
        InModuleScope Wittch.PSModule.WaspAssetCloud -Parameters $_ {
            param($Exception, $Id)
            $record = Resolve-WaspApiError -Exception (New-Object System.InvalidOperationException('outer', $Exception)) -Operation 'POST x' -Mutation -ApiKey (ConvertTo-WaspSecureKey 'unit-test-key-0001')
            $record.FullyQualifiedErrorId | Should -Be $Id
            $record.Exception.Message | Should -Not -Match 'unit-test-key-0001'
            $record.TargetObject.OutcomeUnknown | Should -Be ($Id -in 'WaspTimeout', 'WaspConnectionInterrupted')
        }
    }
}

Describe 'Retries' {
    It 'retries a read after <_>' -ForEach 408, 429, 502, 503, 504 {
        $status = $_
        Set-Reply { param($n) if ($n -eq 1) { New-WaspTestResponse -StatusCode $status -Body '' } else { New-WaspTestResponse -Data @(@{ Data = @(@{ AssetTag = 'T1' }); Messages = @(); HasError = $false }) } }
        (Get-WaspAsset -AssetTag T1).AssetTag | Should -Be 'T1'
        $global:WaspTestCalls.Count | Should -Be 2
        $global:WaspTestDelays.Count | Should -Be 1
    }
    It 'never repeats a write after <_>' -ForEach 500, 502, 503, 504, 408 {
        $status = $_
        Set-Reply { New-WaspTestResponse -StatusCode $status -Body '' }
        Set-WaspSite -SiteName HQ -SiteDescription x -ErrorVariable problem -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        $global:WaspTestCalls.Count | Should -Be 1
        $problem[-1].TargetObject.OutcomeUnknown | Should -BeTrue
    }
    It 'does not repeat a write after a lost connection' {
        Set-Reply { throw [System.IO.IOException]::new('reset') }
        Set-WaspSite -SiteName HQ -SiteDescription x -ErrorVariable problem -ErrorAction SilentlyContinue
        $global:WaspTestCalls.Count | Should -Be 1
        $problem[-1].TargetObject.OutcomeUnknown | Should -BeTrue
    }
    It 'retries a throttled write and honors the Wasp header' {
        Set-Reply { param($n) if ($n -eq 1) { New-WaspTestResponse -StatusCode 429 -Body '' -Headers @{ 'www-authenticate' = 'Wasp-OverloadProtection-Reset 7' } } else { New-WaspTestResponse -Data @{ ResultList = @(@{ ResultCode = 0; Message = 'ok' }); ErrorCount = 0 } } }
        (Set-WaspSite -SiteName HQ -SiteDescription x).Success | Should -BeTrue
        $global:WaspTestDelays[0] | Should -Be 7
    }
    It 'stops after the configured number of retries' {
        Set-Reply { New-WaspTestResponse -StatusCode 503 -Body '' }
        Get-WaspAsset -AssetTag T1 -ErrorAction SilentlyContinue -ErrorVariable problem
        $global:WaspTestCalls.Count | Should -Be 4
        $problem[-1].FullyQualifiedErrorId | Should -BeLike 'WaspServerError*'
    }
    It 'gives up when the server asks for a very long wait' {
        Set-Reply { New-WaspTestResponse -StatusCode 429 -Body '' -Headers @{ 'retry-after' = '3600' } }
        Get-WaspAsset -AssetTag T1 -ErrorAction SilentlyContinue
        $global:WaspTestCalls.Count | Should -Be 1
    }
    It 'reads Retry-After dates and backs off exponentially within the limit' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            Get-WaspRetryDelay -Attempt 1 -BaseDelaySec 2 -Header @{ 'retry-after' = [datetimeoffset]::UtcNow.AddSeconds(30).ToString('r') } | Should -BeGreaterThan 25
            Get-WaspRetryDelay -Attempt 1 -BaseDelaySec 2 -Header @{ 'retry-after' = [datetimeoffset]::UtcNow.AddSeconds(-30).ToString('r') } | Should -Be 0
            foreach ($attempt in 1, 2, 3, 10) {
                $ceiling = [math]::Min(60, 2 * [math]::Pow(2, $attempt - 1))
                $delay = Get-WaspRetryDelay -Attempt $attempt -BaseDelaySec 2 -Header $null
                $delay | Should -BeGreaterOrEqual ($ceiling / 2)
                $delay | Should -BeLessOrEqual ($ceiling + 0.01)
            }
        }
    }
}

Describe 'Paging' {
    BeforeAll {
        function Set-PagedReply {
            param([int]$Total, [int]$Cap = 500, [switch]$HideTotal)
            $script:pageTotal = $Total; $script:pageCap = $Cap; $script:pageHide = [bool]$HideTotal
            Set-Reply {
                param($n, $body)
                $size = [math]::Min($body.PageSize, $script:pageCap)
                $start = ($body.PageNumber - 1) * $size
                $rows = @(for ($i = $start; $i -lt [math]::Min($start + $size, $script:pageTotal); $i++) { @{ AssetTag = "T$i" } })
                New-WaspTestResponse -Data $rows -Total $(if ($script:pageHide) { 0 } else { $script:pageTotal })
            }
        }
    }
    It 'returns every record once with -All' {
        Set-PagedReply -Total 25
        $rows = @(Get-WaspAsset -All -PageSize 10)
        $rows.Count | Should -Be 25
        @($rows.AssetTag | Select-Object -Unique).Count | Should -Be 25
        $global:WaspTestCalls.Count | Should -Be 3
        ($global:WaspTestCalls[1].Body | ConvertFrom-Json).TotalCountFromPriorFetch | Should -Be 25
    }
    It 'continues when the server caps the page size' {
        Set-PagedReply -Total 25 -Cap 5
        @(Get-WaspAsset -All -PageSize 10).Count | Should -Be 25
    }
    It 'stops on a short page when no total is reported' {
        Set-PagedReply -Total 25 -HideTotal
        @(Get-WaspAsset -All -PageSize 10).Count | Should -Be 25
        $global:WaspTestCalls.Count | Should -Be 3
    }
    It 'limits output with -First' {
        Set-PagedReply -Total 25
        @(Get-WaspAsset -First 12 -PageSize 10).Count | Should -Be 12
        $global:WaspTestCalls.Count | Should -Be 2
    }
    It 'warns when only one page is returned' {
        Set-PagedReply -Total 25
        @(Get-WaspAsset -PageSize 10 -WarningVariable warned -WarningAction SilentlyContinue).Count | Should -Be 10
        $warned | Should -Match '10 records of 25'
    }
    It 'returns nothing for an empty result' {
        Set-PagedReply -Total 0
        Get-WaspAsset -All | Should -BeNullOrEmpty
    }
    It 'reports a repeated page instead of looping' {
        Set-Reply { New-WaspTestResponse -Data @(@{ AssetTag = 'A' }, @{ AssetTag = 'B' }) }
        @(Get-WaspAsset -All -PageSize 2 -ErrorAction SilentlyContinue -ErrorVariable problem).Count | Should -Be 2
        $problem[-1].FullyQualifiedErrorId | Should -BeLike 'WaspRepeatedPage*'
        $global:WaspTestCalls.Count | Should -Be 2
        { Get-WaspAsset -All -PageSize 2 -ThrowOnError } | Should -Throw -ErrorId 'WaspRepeatedPage*'
    }
    It 'reports an error in the middle and keeps earlier pages' {
        Set-Reply { param($n) if ($n -eq 1) { New-WaspTestResponse -Data @(@{ AssetTag = 'A' }, @{ AssetTag = 'B' }) -Total 9 } else { New-WaspTestResponse -StatusCode 403 -Body '' } }
        @(Get-WaspAsset -All -PageSize 2 -ErrorAction SilentlyContinue -ErrorVariable problem).Count | Should -Be 2
        $problem.Count | Should -BeGreaterThan 0
    }
    It 'pages raw responses' {
        Set-PagedReply -Total 25
        @(Get-WaspAsset -All -PageSize 10 -Raw).Count | Should -Be 3
    }
}

Describe 'Batches' {
    BeforeAll {
        $okReply = { param($n, $body) New-WaspTestResponse -Data @{ ResultList = @(@($body) | ForEach-Object { @{ ResultCode = 0; Message = 'saved'; HttpStatusCode = 200 } }); ErrorCount = 0 } }
        $rows = 1..5 | ForEach-Object { [pscustomobject]@{ AssetTag = "T$_"; AssetTypeNumber = 'LAP'; SiteName = 'HQ'; LocationCode = 'IT' } }
    }
    It 'splits records by batch size and reports one result each' {
        Set-Reply $okReply
        $results = @($rows | New-WaspAsset -BatchSize 2)
        $global:WaspTestCalls.Count | Should -Be 3
        $results.Name | Should -Be @('T1', 'T2', 'T3', 'T4', 'T5')
        $results.Success | Should -Not -Contain $false
    }
    It 'reports partial failure per record' {
        Set-Reply { New-WaspTestResponse -HasError -Data @{ ResultList = @(@{ ResultCode = 0; Message = 'ok' }, @{ ResultCode = -30017; Message = 'Asset not found'; FieldName = 'AssetTag' }); ErrorCount = 1 } }
        $results = @($rows[0..1] | New-WaspAsset -ErrorAction SilentlyContinue -ErrorVariable problem)
        $results.Success | Should -Be @($true, $false)
        $results[1].Name | Should -Be 'T2'
        $problem[-1].TargetObject.InputRecord.AssetTag | Should -Be 'T2'
        $problem[-1].Exception.Message | Should -Match 'Asset not found'
    }
    It 'does not claim success when failures cannot be matched' {
        Set-Reply { New-WaspTestResponse -HasError -Messages @(@{ ResultCode = -1; Message = 'Nothing saved' }) }
        $results = @($rows | New-WaspAsset -ErrorAction SilentlyContinue)
        $results.Success | Should -Be @($false)
        Set-Reply { New-WaspTestResponse -Data @{ ResultList = @(); ErrorCount = 2 } }
        @($rows | New-WaspAsset -ErrorAction SilentlyContinue).Success | Should -Be @($false)
    }
    It 'stops after a failed request and says how much was not sent' {
        Set-Reply { New-WaspTestResponse -StatusCode 500 -Body '' }
        $rows | New-WaspAsset -BatchSize 2 -ErrorAction SilentlyContinue -WarningVariable warned -WarningAction SilentlyContinue
        $global:WaspTestCalls.Count | Should -Be 1
        $warned | Should -Match '^3 more'
    }
    It 'skips invalid records and sends the rest' {
        Set-Reply $okReply
        $mixed = @($rows[0], [pscustomobject]@{ AssetTag = 'T9'; AssetTypeNumber = 'LAP'; SiteName = 'HQ'; LocationCode = 'IT'; AssetPdCost = 'abc' })
        $results = @($mixed | New-WaspAsset -ErrorAction SilentlyContinue -ErrorVariable problem)
        $results.Count | Should -Be 1
        $problem[-1].FullyQualifiedErrorId | Should -BeLike 'WaspInvalidInput*'
        { $mixed | New-WaspAsset -ThrowOnError } | Should -Throw
    }
    It 'terminates on the first failure with -ThrowOnError' {
        Set-Reply { New-WaspTestResponse -HasError -Data @{ ResultList = @(@{ ResultCode = -5; Message = 'no' }) } }
        { $rows[0] | New-WaspAsset -ThrowOnError } | Should -Throw
    }
    It 'returns the raw response with -Raw and still reports errors' {
        Set-Reply { New-WaspTestResponse -HasError -Data @{ ResultList = @(@{ ResultCode = -5; Message = 'no' }); ErrorCount = 1 } }
        $raw = $rows[0] | New-WaspAsset -Raw -ErrorAction SilentlyContinue -ErrorVariable problem
        $raw.BatchNumber | Should -Be 7
        $problem.Count | Should -BeGreaterThan 0
    }
    It 'groups updates by the fields they change' {
        Set-Reply { New-WaspTestResponse -Data @{ ResultList = @(); ErrorCount = 0 } }
        @([pscustomobject]@{ EmployeeNumber = 'E1'; EmployeeLastName = 'A' }, [pscustomobject]@{ EmployeeNumber = 'E2'; EmployeeTitle = 'B' }, [pscustomobject]@{ EmployeeNumber = 'E3'; EmployeeLastName = 'C' }) | Set-WaspEmployee | Out-Null
        $global:WaspTestCalls.Count | Should -Be 2
        $bodies = $global:WaspTestCalls | ForEach-Object { $_.Body | ConvertFrom-Json }
        @($bodies | Where-Object { $_.ApplicableFields -contains 'EmployeeLastName' }).Data.EmployeeNumber | Should -Be @('E1', 'E3')
    }
    It 'warns when an all-or-nothing transaction needs several requests' {
        Set-Reply $okReply
        'T1', 'T2', 'T3' | Invoke-WaspAssetCheckIn -BatchSize 2 -WarningVariable warned -WarningAction SilentlyContinue | Out-Null
        $warned | Should -Match '2 requests'
    }
    It 'accepts CSV input' {
        Set-Reply $okReply
        $path = Join-Path $TestDrive 'in.csv'
        Set-Content -LiteralPath $path -Value "AssetTag,AssigneeType,AssigneeNumber,Quantity`nT1,Employee,E1,2`nT2,Vendor,V1,1"
        Import-Csv -LiteralPath $path | Invoke-WaspAssetCheckOut | Out-Null
        $body = $global:WaspTestCalls[0].Body | ConvertFrom-Json
        $body[0].EmployeeNumber | Should -Be 'E1'
        $body[1].VendorNumber | Should -Be 'V1'
        $body[1].PSObject.Properties.Name | Should -Not -Contain 'EmployeeNumber'
    }
}

Describe 'Lookups' {
    It 'emits found records and reports the missing one' {
        Set-Reply { New-WaspTestResponse -HasError -Messages @(@{ ResultCode = -1; Message = 'some failed' }) -Data @(@{ Data = @(@{ AssetTag = 'T1' }); Messages = @(); HasError = $false }, @{ Data = $null; Messages = @(@{ ResultCode = -30017; Message = 'not found' }); HasError = $true }) }
        $rows = @('T1', 'T2' | Get-WaspAsset -ErrorAction SilentlyContinue -ErrorVariable problem)
        $rows.AssetTag | Should -Be 'T1'
        @($problem | Where-Object { $_.Exception.Message -match "T2" }).Count | Should -BeGreaterThan 0
    }
    It 'sends no request without keys' {
        Set-Reply { throw 'sent' }
        @() | Get-WaspAsset
        ' ' | Get-WaspSite
        $global:WaspTestCalls.Count | Should -Be 0
    }
    It 'reports an empty model as not found' {
        Set-Reply { New-WaspTestResponse -Data @{ SiteName = $null } }
        Get-WaspSite -SiteName HQ -Basic -ErrorAction SilentlyContinue -ErrorVariable problem | Should -BeNullOrEmpty
        $problem[-1].FullyQualifiedErrorId | Should -BeLike 'WaspNotFound*'
    }
    It 'treats the documented no-match code as an empty result' {
        Set-Reply { New-WaspTestResponse -HasError -Messages @(@{ ResultCode = -40003; Message = 'Site invalid' }) }
        Find-WaspSite -SearchPattern zz -ErrorVariable problem | Should -BeNullOrEmpty
        $problem | Should -BeNullOrEmpty
    }
    It 'warns when a search reaches the documented cap' {
        Set-Reply { New-WaspTestResponse -Data @(1..500 | ForEach-Object { @{ AssetTag = "T$_" } }) }
        @(Find-WaspAsset -SearchPattern T -WarningVariable warned -WarningAction SilentlyContinue).Count | Should -Be 500
        $warned | Should -Match '500'
    }
}

Describe 'Assignees and limits' {
    It 'needs type and number together for a check-in' {
        Set-Reply { throw 'sent' }
        Invoke-WaspAssetCheckIn -AssetTag T1 -AssigneeType Employee -ErrorAction SilentlyContinue -ErrorVariable problem
        $problem[-1].Exception.Message | Should -Match 'used together'
        $global:WaspTestCalls.Count | Should -Be 0
    }
    It 'rejects zero quantities and version 1 groups' {
        { Invoke-WaspAssetDisposal -AssetTag T1 -DisposeReason x -Quantity 0 } | Should -Throw
        { Invoke-WaspAssetAudit -AssetTag T1 -GroupTag G -ApiVersion 1 } | Should -Throw '*ApiVersion 2*'
    }
}

Describe 'Files' {
    It 'refuses to overwrite and replaces with -Force' {
        $path = Join-Path $TestDrive 'out.csv'
        Set-Content -LiteralPath $path -Value 'old'
        { Export-WaspAsset -Path $path } | Should -Throw '*already exists*'
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { [IO.File]::WriteAllText($OutFile, 'new'); [pscustomobject]@{ StatusCode = 200; Headers = @{ 'content-type' = 'text/csv' }; Body = $null } }
        Export-WaspAsset -Path $path -Force | Out-Null
        Get-Content -LiteralPath $path | Should -Be 'new'
    }
    It 'keeps the old file and leaves nothing behind when the transfer fails' {
        $path = Join-Path $TestDrive 'keep.csv'
        Set-Content -LiteralPath $path -Value 'old'
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { [IO.File]::WriteAllText($OutFile, '{"Data":null,"HasError":true,"Messages":[{"ResultCode":-1,"Message":"no permission"}]}'); [pscustomobject]@{ StatusCode = 200; Headers = @{ 'content-type' = 'application/json' }; Body = $null } }
        Export-WaspAsset -Path $path -Force -ErrorAction SilentlyContinue -ErrorVariable problem | Should -BeNullOrEmpty
        $problem[-1].Exception.Message | Should -Match 'no permission'
        Get-Content -LiteralPath $path | Should -Be 'old'
        @(Get-ChildItem -LiteralPath $TestDrive -Filter '*.partial' -Force).Count | Should -Be 0
    }
    It 'saves <Name> as <Expected>' -ForEach @(
        @{ Name = '../../evil.txt'; Expected = 'evil.txt' }, @{ Name = 'C:\x\evil.txt'; Expected = 'evil.txt' }, @{ Name = 'a:b*.txt'; Expected = 'a_b_.txt' }
        @{ Name = 'CON.txt'; Expected = '_CON.txt' }, @{ Name = '..'; Expected = '11111111-2222-3333-4444-555555555555' }, @{ Name = ''; Expected = '11111111-2222-3333-4444-555555555555' }
    ) {
        $folder = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        [void](New-Item -ItemType Directory -Path $folder)
        Mock -ModuleName Wittch.PSModule.WaspAssetCloud Send-WaspHttpRequest { [IO.File]::WriteAllText($OutFile, 'x'); [pscustomobject]@{ StatusCode = 200; Headers = @{}; Body = $null } }
        $file = Save-WaspAttachment -AttachmentGuid 11111111-2222-3333-4444-555555555555 -AttachmentFileName $Name -Destination $folder
        $file.Name | Should -BeExactly $Expected
        $file.DirectoryName | Should -Be (Get-Item -LiteralPath $folder).FullName
    }
    It 'rejects missing folders and files' {
        { Save-WaspAttachment -AttachmentGuid ([guid]::NewGuid()) -Destination (Join-Path $TestDrive 'none') } | Should -Throw '*does not exist*'
        { Export-WaspAsset -Path (Join-Path $TestDrive 'none/x.csv') } | Should -Throw '*does not exist*'
        Add-WaspAttachment -Path (Join-Path $TestDrive 'none.pdf') -AssociatedTag T1 -FormType Asset -ErrorAction SilentlyContinue -ErrorVariable problem
        $problem.Count | Should -BeGreaterThan 0
    }
}
