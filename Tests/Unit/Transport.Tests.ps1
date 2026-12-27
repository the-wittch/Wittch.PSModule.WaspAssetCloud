# Sends real HTTP requests to a listener on 127.0.0.1. HTTPS enforcement sits above this layer.
BeforeAll {
    Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'TestHelpers.psm1') -Force
    Import-WaspTestModule
    $probe = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
    $probe.Start(); $port = $probe.LocalEndpoint.Port; $probe.Stop()
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://127.0.0.1:$port/")
    $listener.Start()
    $seen = [hashtable]::Synchronized(@{ Paths = New-Object System.Collections.ArrayList })
    $server = [powershell]::Create()
    [void]$server.AddScript({
            param($Listener, $Seen)
            while ($Listener.IsListening) {
                try { $context = $Listener.GetContext() } catch { break }
                $request = $context.Request; $response = $context.Response
                $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
                $Seen['Body'] = $reader.ReadToEnd()
                $Seen['Authorization'] = $request.Headers['Authorization']
                $Seen['ContentType'] = $request.ContentType
                $Seen['Method'] = $request.HttpMethod
                $Seen['UserAgent'] = $request.UserAgent
                [void]$Seen.Paths.Add($request.RawUrl)
                $bytes = [System.Text.Encoding]::UTF8.GetBytes('{"Data":"caf' + [char]0xE9 + '","HasError":false,"Messages":[]}')
                switch -Wildcard ($request.RawUrl) {
                    '/redirect' { $response.StatusCode = 302; $response.RedirectLocation = '/stolen' }
                    '/slow' { Start-Sleep -Milliseconds 3000 }
                    '/error' { $response.StatusCode = 503; $response.Headers['Retry-After'] = '9' }
                    '/large' { $bytes = New-Object byte[] 3000000 }
                }
                try {
                    $response.ContentType = 'application/json'
                    $response.ContentLength64 = $bytes.Length
                    $response.OutputStream.Write($bytes, 0, $bytes.Length)
                    $response.Close()
                }
                catch { $Seen['Aborted'] = $true }
            }
        }).AddArgument($listener).AddArgument($seen)
    $running = $server.BeginInvoke()
    function Send-Test {
        param([string]$Path, [string]$Method = 'POST', [string]$Body, [int]$Timeout = 10, [string]$OutFile)
        InModuleScope Wittch.PSModule.WaspAssetCloud -Parameters @{ Target = "http://127.0.0.1:$port$Path"; Verb = $Method; Json = $Body; Seconds = $Timeout; File = $OutFile } {
            param($Target, $Verb, $Json, $Seconds, $File)
            Send-WaspHttpRequest -Uri $Target -Method $Verb -ApiKey (ConvertTo-WaspSecureKey 'unit-test-key-0003') -JsonBody $Json -TimeoutSec $Seconds -OutFile $File
        }
    }
}
AfterAll {
    $listener.Stop(); $listener.Close()
    [void]$running.AsyncWaitHandle.WaitOne(4000)
    $server.Dispose()
}

Describe 'HTTP transport' {
    It 'sends the bearer token and UTF-8 JSON, and decodes UTF-8 without a charset' {
        $response = Send-Test -Path '/ok' -Body "{`"a`":`"$([char]0xFC)`"}"
        $response.StatusCode | Should -Be 200
        ($response.Body | ConvertFrom-Json).Data | Should -BeExactly "caf$([char]0xE9)"
        $response.Headers['content-type'] | Should -Be 'application/json'
        $seen['Body'] | Should -BeExactly "{`"a`":`"$([char]0xFC)`"}"
        $seen['Authorization'] | Should -BeExactly 'Bearer unit-test-key-0003'
        $seen['ContentType'] | Should -Match 'application/json; ?charset=utf-8'
        $seen['UserAgent'] | Should -Match '^Wittch\.PSModule\.WaspAssetCloud/2\.0\.0$'
    }
    It 'sends GET without a body' {
        (Send-Test -Path '/ok' -Method GET).StatusCode | Should -Be 200
        $seen['Method'] | Should -Be 'GET'
        $seen['Body'] | Should -BeNullOrEmpty
    }
    It 'does not follow redirects' {
        (Send-Test -Path '/redirect').StatusCode | Should -Be 302
        $seen.Paths | Should -Not -Contain '/stolen'
    }
    It 'returns error statuses with headers' {
        $response = Send-Test -Path '/error'
        $response.StatusCode | Should -Be 503
        $response.Headers['retry-after'] | Should -Be '9'
    }
    It 'streams to a file' {
        $file = Join-Path $TestDrive 'large.bin'
        (Send-Test -Path '/large' -OutFile $file).Body | Should -BeNullOrEmpty
        (Get-Item -LiteralPath $file).Length | Should -Be 3000000
    }
    It 'does not write an error response to the file' {
        $file = Join-Path $TestDrive 'error.bin'
        (Send-Test -Path '/error' -OutFile $file).StatusCode | Should -Be 503
        Test-Path -LiteralPath $file | Should -BeFalse
    }
    It 'times out' {
        { Send-Test -Path '/slow' -Timeout 1 } | Should -Throw '*1 seconds*'
    }
    It 'leaves the process-wide TLS settings and certificate checks alone' {
        [System.Net.ServicePointManager]::ServerCertificateValidationCallback | Should -BeNullOrEmpty
        InModuleScope Wittch.PSModule.WaspAssetCloud { $script:WaspHttpClient.DefaultRequestHeaders.Authorization | Should -BeNullOrEmpty }
    }
}
