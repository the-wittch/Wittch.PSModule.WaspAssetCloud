function Send-WaspHttpRequest {
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Used in a script block.')]
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [uri]$Uri,

        [Parameter(Mandatory)]
        [string]$Method,

        [Parameter(Mandatory)]
        [System.Security.SecureString]$ApiKey,

        [AllowNull()]
        [string]$JsonBody,

        [Parameter(Mandatory)]
        [int]$TimeoutSec,

        [string]$OutFile
    )

    $client = Get-WaspHttpClient
    $request = New-Object System.Net.Http.HttpRequestMessage((New-Object System.Net.Http.HttpMethod($Method)), $Uri)
    $cancellation = New-Object System.Threading.CancellationTokenSource
    $response = $null
    $source = $null
    $target = $null
    $completed = $false
    $deadline = [System.Diagnostics.Stopwatch]::StartNew()

    # Waiting on .Result would block Ctrl+C.
    $wait = {
        param($Task)
        while (-not $Task.IsCompleted) {
            if ($deadline.Elapsed.TotalSeconds -ge $TimeoutSec) {
                throw (New-Object System.TimeoutException("No complete response within $TimeoutSec seconds."))
            }
            try { [void]$Task.Wait(50) } catch { break }
        }
        return , $Task.GetAwaiter().GetResult()
    }

    try {
        $request.Headers.Authorization = New-Object System.Net.Http.Headers.AuthenticationHeaderValue('Bearer', (ConvertFrom-WaspSecureString -SecureString $ApiKey))
        [void]$request.Headers.TryAddWithoutValidation('User-Agent', "$($script:WaspModuleName)/$($MyInvocation.MyCommand.Module.Version)")
        [void]$request.Headers.TryAddWithoutValidation('Accept', 'application/json, text/csv, application/octet-stream, */*;q=0.5')
        if ($Method -ne 'GET') {
            $bytes = if ([string]::IsNullOrEmpty($JsonBody)) { New-Object byte[] 0 } else { [System.Text.Encoding]::UTF8.GetBytes($JsonBody) }
            $request.Content = New-Object System.Net.Http.ByteArrayContent(, $bytes)
            [void]$request.Content.Headers.TryAddWithoutValidation('Content-Type', 'application/json; charset=utf-8')
        }

        $response = & $wait $client.SendAsync($request, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead, $cancellation.Token)

        $headers = @{}
        foreach ($collection in @($response.Headers, $response.Content.Headers)) {
            foreach ($header in $collection) {
                $headers[$header.Key.ToLowerInvariant()] = @($header.Value) -join ', '
            }
        }

        $status = [int]$response.StatusCode
        $body = $null
        if ($OutFile -and $status -ge 200 -and $status -lt 300) {
            $source = & $wait $response.Content.ReadAsStreamAsync()
            $target = [System.IO.File]::Open($OutFile, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write)
            [void](& $wait $source.CopyToAsync($target, 81920, $cancellation.Token))
        }
        else {
            # 5.1 assumes ISO-8859-1 when no charset is given.
            $buffer = & $wait $response.Content.ReadAsByteArrayAsync()
            $body = [System.Text.Encoding]::UTF8.GetString($buffer).TrimStart([char]0xFEFF)
        }

        $completed = $true
        return [pscustomobject]@{
            StatusCode = $status
            Headers    = $headers
            Body       = $body
        }
    }
    finally {
        if (-not $completed) { $cancellation.Cancel() }
        if ($target) { $target.Dispose() }
        if ($source) { $source.Dispose() }
        if ($response) { $response.Dispose() }
        $request.Dispose()
        $cancellation.Dispose()
    }
}
