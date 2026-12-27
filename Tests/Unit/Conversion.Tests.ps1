BeforeAll {
    Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelpers.psm1') -Force
    Import-WaspTestModule
    Set-WaspTestEnvironment -Path (Join-Path $TestDrive 'config')
}

Describe 'Tenant address validation' {
    It 'accepts <Url>' -ForEach @(
        @{ Url = 'https://contoso.waspassetcloud.com'; Expected = 'https://contoso.waspassetcloud.com/' }
        @{ Url = ' https://Contoso.WaspAssetCloud.com/ '; Expected = 'https://contoso.waspassetcloud.com/' }
    ) {
        InModuleScope Wittch.PSModule.WaspAssetCloud -Parameters $_ { param($Url, $Expected) (Resolve-WaspBaseUri -BaseUrl $Url).AbsoluteUri | Should -BeExactly $Expected }
    }
    It 'rejects <Url>' -ForEach @(
        '', 'contoso', 'http://contoso.waspassetcloud.com', 'ftp://contoso.waspassetcloud.com', 'https://', 'https://www.waspassetcloud.com',
        'https://waspassetcloud.com', 'https://a.b.waspassetcloud.com', 'https://evilwaspassetcloud.com', 'https://waspassetcloud.com.evil.test',
        'https://contoso.waspassetcloud.com.evil.test', 'https://yourtenant.waspassetcloud.com', 'https://contoso.waspassetcloud.com/Help/Api',
        'https://contoso.waspassetcloud.com?x=1', 'https://contoso.waspassetcloud.com#x', 'https://contoso.waspassetcloud.com:8443',
        'https://contoso.waspassetcloud.com@evil.test', 'https://contoso.waspassetcloud.com\@evil.test', 'https://10.0.0.1', "https://contoso.waspassetcloud.com`nx",
        'file:///etc/passwd', 'https://con_toso.waspassetcloud.com', 'https://contoso.waspassetcloud.com.'
    ).ForEach({ @{ Url = $_ } }) {
        InModuleScope Wittch.PSModule.WaspAssetCloud -Parameters $_ { param($Url) { Resolve-WaspBaseUri -BaseUrl $Url } | Should -Throw }
    }
    It 'does not repeat a password from the address' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            $message = try { Resolve-WaspBaseUri -BaseUrl 'https://user:hunter2@contoso.waspassetcloud.com' } catch { $_.Exception.Message }
            $message | Should -Match 'embedded credentials'
            $message | Should -Not -Match 'hunter2'
        }
    }
    It 'trusts another host only with -AllowCustomHost, and still requires HTTPS' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            { Resolve-WaspBaseUri -BaseUrl 'https://assets.contoso.test' } | Should -Throw '*AllowCustomHost*'
            (Resolve-WaspBaseUri -BaseUrl 'https://assets.contoso.test:8443' -AllowCustomHost).Authority | Should -Be 'assets.contoso.test:8443'
            { Resolve-WaspBaseUri -BaseUrl 'http://assets.contoso.test' -AllowCustomHost } | Should -Throw '*HTTPS*'
        }
    }
}

Describe 'Request addresses' {
    It 'rejects <Endpoint>' -ForEach @('https://evil.test/x', '//evil.test/x', '/public-api/x', 'public-api/../x', 'public-api/x?y=1', 'public-api\x', 'other/x', 'public-api/x#y').ForEach({ @{ Endpoint = $_ } }) {
        InModuleScope Wittch.PSModule.WaspAssetCloud -Parameters $_ { param($Endpoint) { New-WaspRequestUri -BaseUri 'https://unittest.waspassetcloud.com/' -Endpoint $Endpoint } | Should -Throw }
    }
    It 'escapes <Value> into one path segment' -ForEach @(
        @{ Value = 'A/B'; Expected = 'A%2FB' }, @{ Value = 'A B?c#d'; Expected = 'A%20B%3Fc%23d' }, @{ Value = "caf$([char]0xE9)"; Expected = 'caf%C3%A9' }, @{ Value = '50%'; Expected = '50%25' }
    ) {
        InModuleScope Wittch.PSModule.WaspAssetCloud -Parameters $_ { param($Value, $Expected) ConvertTo-WaspPathSegment -Value $Value | Should -BeExactly $Expected }
    }
    It 'rejects dot segments' {
        InModuleScope Wittch.PSModule.WaspAssetCloud { foreach ($value in '.', '..') { { ConvertTo-WaspPathSegment -Value $value } | Should -Throw } }
    }
}

Describe 'API key normalization' {
    It 'strips quotes and whitespace' {
        InModuleScope Wittch.PSModule.WaspAssetCloud { ConvertFrom-WaspSecureString -SecureString (ConvertTo-WaspSecureKey -ApiKey " 'unit-key' ") | Should -BeExactly 'unit-key' }
    }
    It 'rejects empty, multi-line and non-ASCII keys without repeating them' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            foreach ($value in '', '  ', "secretpart`r`nX-Evil: 1", 'secret part', "secretpart$([char]0xE9)") {
                $message = try { ConvertTo-WaspSecureKey -ApiKey $value; 'no error' } catch { $_.Exception.Message }
                $message | Should -Not -Be 'no error'
                $message | Should -Not -Match 'secret ?part'
            }
        }
    }
}

Describe 'Redaction' {
    It 'removes known keys, bearer tokens and control characters' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            $key = ConvertTo-WaspSecureKey -ApiKey 'unit-test-key-0001'
            $text = Protect-WaspSensitiveText -Text "key unit-test-key-0001 Authorization: Bearer abcdef123456 $([char]27)[31mred" -ApiKey $key
            $text | Should -Not -Match 'unit-test-key-0001|abcdef123456'
            $text.Contains([string][char]27) | Should -BeFalse
        }
    }
}

Describe 'JSON' {
    It 'keeps one-item and nested arrays' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            ConvertTo-WaspJson -InputObject @('a') | Should -BeExactly '["a"]'
            ConvertTo-WaspJson -InputObject @(@{ a = @(@(1), @()) }) | Should -BeExactly '[{"a":[[1],[]]}]'
            ConvertTo-WaspJson -InputObject $null | Should -BeExactly 'null'
        }
    }
    It 'converts dates, bytes, enums, switches and unicode' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            $date = [datetime]::SpecifyKind([datetime]'2026-01-31T08:30:00', 'Utc')
            $value = [ordered]@{ d = $date; u = [datetime]'2026-01-31'; o = [datetimeoffset]'2026-01-31T00:00:00+02:00'; b = [byte[]](1, 2, 3); s = [switch]$true; g = [guid]::Empty; e = [System.DayOfWeek]::Monday; t = "caf$([char]0xE9)"; c = [char]'x'; n = [DBNull]::Value }
            $json = ConvertTo-WaspJson -InputObject $value
            $json | Should -Match '"d":"2026-01-31T08:30:00.000Z","u":"2026-01-31T00:00:00.000","o":"2026-01-31T00:00:00.000\+02:00","b":"AQID","s":true,"g":"00000000-0000-0000-0000-000000000000","e":1'
            ($json | ConvertFrom-Json).t | Should -BeExactly "caf$([char]0xE9)"
            ($json | ConvertFrom-Json).n | Should -BeNullOrEmpty
        }
    }
    It 'refuses circular references, NaN and credentials' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            $loop = @{}; $loop['self'] = $loop
            { ConvertTo-WaspJson -InputObject $loop } | Should -Throw '*nested*'
            { ConvertTo-WaspJson -InputObject @([double]::NaN) } | Should -Throw
            { ConvertTo-WaspJson -InputObject @{ k = (New-Object System.Security.SecureString) } } | Should -Throw '*Credentials*'
        }
    }
}

Describe 'Record conversion' {
    It 'omits blank columns, or sends them as null with -IncludeEmpty' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            $row = [pscustomobject]@{ AssetTag = 'T1'; AssetDescription = ''; Nonsense = 'x' }
            $seen = New-Object 'System.Collections.Generic.HashSet[string]'
            $record = ConvertTo-WaspRecord -Model AssetInfo -InputObject $row -WarnedColumn $seen -WarningVariable warned -WarningAction SilentlyContinue
            @($record.Keys) | Should -Be @('AssetTag')
            $warned | Should -Match 'Nonsense'
            $again = ConvertTo-WaspRecord -Model AssetInfo -InputObject $row -IncludeEmpty -WarnedColumn $seen -WarningVariable warnedAgain
            $again.Contains('AssetDescription') | Should -BeTrue
            $again['AssetDescription'] | Should -BeNullOrEmpty
            $warnedAgain | Should -BeNullOrEmpty
        }
    }
    It 'converts <Type> value <Value>' -ForEach @(
        @{ Type = 'bool'; Value = 'Yes'; Expected = $true }, @{ Type = 'bool'; Value = '0'; Expected = $false }, @{ Type = 'int'; Value = ' 12 '; Expected = 12 }
        @{ Type = 'decimal'; Value = '1.25'; Expected = 1.25 }, @{ Type = 'string'; Value = 5; Expected = '5' }, @{ Type = 'date'; Value = '2026-01-31'; Expected = [datetime]'2026-01-31' }
        @{ Type = 'any'; Value = 'x'; Expected = 'x' }
    ) {
        InModuleScope Wittch.PSModule.WaspAssetCloud -Parameters $_ { param($Type, $Value, $Expected) ConvertTo-WaspFieldValue -Name F -Type $Type -Value $Value | Should -Be $Expected }
    }
    It 'rejects <Type> value <Value>' -ForEach @(
        @{ Type = 'bool'; Value = 'maybe' }, @{ Type = 'int'; Value = '1.5' }, @{ Type = 'decimal'; Value = '1,5' }, @{ Type = 'date'; Value = 'soon' }
        @{ Type = 'string'; Value = @(1, 2) }, @{ Type = 'bytes'; Value = 'x' }, @{ Type = 'model[]:AssetInfo'; Value = 'x' }
    ) {
        InModuleScope Wittch.PSModule.WaspAssetCloud -Parameters $_ { param($Type, $Value) { ConvertTo-WaspFieldValue -Name F -Type $Type -Value $Value } | Should -Throw 'F *' }
    }
    It 'maps custom fields by value type' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            $fields = @(ConvertTo-WaspCustomField -Value ([ordered]@{ A = 'x'; B = 5; C = [datetime]'2026-01-31'; D = $null }))
            $fields[0]['DcfTextValue'] | Should -Be 'x'
            $fields[1]['DcfNumberValue'] | Should -Be 5
            $fields[2]['DcfDateValue'] | Should -Be ([datetime]'2026-01-31')
            $fields[3].Contains('DcfTextValue') | Should -BeTrue
            (ConvertTo-WaspCustomField -Value @([pscustomobject]@{ DcfLabel = 'A'; DcfTextValue = 'x' }))['DcfTextValue'] | Should -Be 'x'
            { ConvertTo-WaspCustomField -Value 'text' } | Should -Throw
            { ConvertTo-WaspCustomField -Value @(@{ DcfTextValue = 'x' }) } | Should -Throw '*DcfLabel*'
        }
    }
    It 'rejects plain values as records' {
        InModuleScope Wittch.PSModule.WaspAssetCloud { { ConvertTo-WaspRecord -Model AssetInfo -InputObject 'T1' } | Should -Throw '*object*' }
    }
}

Describe 'Filters' {
    It 'accepts v1 style and API style operators' {
        (New-WaspFilter AssetTag startswith LAP).Operator | Should -Be 'startswith'
        { New-WaspFilter AssetTag like LAP } | Should -Throw
    }
    It 'rejects unknown operators and keys' {
        InModuleScope Wittch.PSModule.WaspAssetCloud {
            { ConvertTo-WaspFilter -InputObject @{ Field = 'A'; Operator = 'or'; Value = 1 } } | Should -Throw '*not supported*'
            { ConvertTo-WaspFilter -InputObject @{ Field = 'A'; Logic = 'or' } } | Should -Throw '*not supported*'
            { ConvertTo-WaspFilter -InputObject @{ Value = 1 } } | Should -Throw '*Field*'
            { New-WaspSearchBody -Parameter @{ Descending = $true } } | Should -Throw '*SortBy*'
        }
    }
}
