function Resolve-WaspApiError {
    [CmdletBinding(DefaultParameterSetName = 'Status')]
    [OutputType([System.Management.Automation.ErrorRecord])]
    param(
        [Parameter(Mandatory, ParameterSetName = 'Exception')]
        [System.Exception]$Exception,

        [Parameter(Mandatory, ParameterSetName = 'Status')]
        [object]$Response,

        [Parameter(Mandatory)]
        [string]$Operation,

        [switch]$Mutation,

        [System.Security.SecureString]$ApiKey
    )

    $unknown = 'The change may or may not have been applied. Check the current state in AssetCloud before repeating it.'

    if ($PSCmdlet.ParameterSetName -eq 'Exception') {
        $chain = New-Object System.Collections.Generic.List[System.Exception]
        for ($current = $Exception; $current; $current = $current.InnerException) { $chain.Add($current) }
        $socket = $chain | Where-Object { $_ -is [System.Net.Sockets.SocketException] } | Select-Object -First 1
        $web = $chain | Where-Object { $_ -is [System.Net.WebException] } | Select-Object -First 1
        $common = @{ Operation = $Operation }

        if ($chain | Where-Object { $_ -is [System.TimeoutException] -or $_ -is [System.OperationCanceledException] }) {
            $advice = if ($Mutation) { $unknown } else { 'Try again, or raise the limit with -TimeoutSec or Set-WaspConfig -TimeoutSec.' }
            return New-WaspErrorRecord @common -ErrorId 'WaspTimeout' -Category OperationTimeout -OutcomeUnknown:$Mutation -Message "The request timed out. $advice" -Recommendation $advice
        }
        if (($chain | Where-Object { $_ -is [System.Security.Authentication.AuthenticationException] }) -or ($web -and [string]$web.Status -in @('TrustFailure', 'SecureChannelFailure'))) {
            $advice = 'Check the BaseUrl, the system clock and the trusted root certificates. Certificate validation cannot be turned off.'
            return New-WaspErrorRecord @common -ErrorId 'WaspCertificateFailure' -Category SecurityError -Message "A trusted TLS connection could not be established. $advice" -Recommendation $advice
        }
        if (($socket -and [string]$socket.SocketErrorCode -in @('HostNotFound', 'TryAgain', 'NoData')) -or ($web -and [string]$web.Status -in @('NameResolutionFailure', 'ProxyNameResolutionFailure'))) {
            $advice = 'Check the tenant name in the BaseUrl and the DNS or proxy settings.'
            return New-WaspErrorRecord @common -ErrorId 'WaspDnsFailure' -Category ResourceUnavailable -Message "The AssetCloud host name could not be resolved. $advice" -Recommendation $advice
        }
        if (($socket -and [string]$socket.SocketErrorCode -in @('ConnectionRefused', 'HostUnreachable', 'NetworkUnreachable')) -or ($web -and [string]$web.Status -eq 'ConnectFailure')) {
            $advice = 'Check the network connection, firewall and proxy.'
            return New-WaspErrorRecord @common -ErrorId 'WaspConnectionFailure' -Category ConnectionError -Message "AssetCloud could not be reached. $advice" -Recommendation $advice
        }

        $detail = Protect-WaspSensitiveText -Text $chain[$chain.Count - 1].Message -ApiKey $ApiKey -MaximumLength 500
        $advice = if ($Mutation) { $unknown } else { 'Check the network connection and try again.' }
        return New-WaspErrorRecord @common -ErrorId 'WaspConnectionInterrupted' -Category ConnectionError -OutcomeUnknown:$Mutation -Message "The connection failed: $detail $advice" -Recommendation $advice
    }

    $status = [int]$Response.StatusCode
    $uncertain = $false
    switch ($status) {
        400 { $id = 'WaspBadRequest'; $category = 'InvalidArgument'; $text = 'The request was rejected as invalid.'; $advice = 'Check the supplied values.' }
        401 { $id = 'WaspAuthenticationFailed'; $category = 'AuthenticationError'; $text = 'The API key was not accepted.'; $advice = 'Check that the key is current and belongs to this tenant, then save or connect again.' }
        403 { $id = 'WaspPermissionDenied'; $category = 'PermissionDenied'; $text = 'The API user is not allowed to do this.'; $advice = "Grant the required permission to the API user's role in AssetCloud. The command help lists it." }
        404 { $id = 'WaspNotFound'; $category = 'ObjectNotFound'; $text = 'The address was not found.'; $advice = 'Check the BaseUrl and that this server version offers the operation.' }
        405 { $id = 'WaspMethodNotAllowed'; $category = 'InvalidOperation'; $text = 'The server does not allow this method.'; $advice = 'Check that this server version offers the operation.' }
        408 { $id = 'WaspTimeout'; $category = 'OperationTimeout'; $text = 'The server timed out waiting for the request.'; $advice = 'Try again with fewer records.'; $uncertain = $true }
        409 { $id = 'WaspConflict'; $category = 'ResourceExists'; $text = 'The request conflicts with the current state.'; $advice = 'Read the current record and try again.' }
        413 { $id = 'WaspPayloadTooLarge'; $category = 'LimitsExceeded'; $text = 'The request is too large.'; $advice = 'Use a smaller -BatchSize or a smaller file.' }
        422 { $id = 'WaspValidationFailed'; $category = 'InvalidData'; $text = 'The server could not process the supplied values.'; $advice = 'Check the supplied values.' }
        429 { $id = 'WaspRateLimited'; $category = 'LimitsExceeded'; $text = 'AssetCloud is throttling requests.'; $advice = 'Wait and try again, or raise -MaximumRetryCount with Set-WaspConfig.' }
        default {
            if ($status -ge 300 -and $status -lt 400) {
                $id = 'WaspRedirectBlocked'; $category = 'SecurityError'
                $text = "The server answered with a redirect ($status), which was not followed because it could expose the API key."
                $advice = 'Check that the BaseUrl is the exact tenant root.'
            }
            elseif ($status -ge 500) {
                $id = 'WaspServerError'; $category = 'ResourceUnavailable'; $uncertain = $true
                $text = switch ($status) { 502 { 'Bad gateway.' } 503 { 'The service is unavailable.' } 504 { 'Gateway timeout.' } default { 'The server reported an internal error.' } }
                $advice = 'Try again later. If it continues, contact Wasp support with the correlation ID.'
            }
            else {
                $id = 'WaspHttpError'; $category = 'InvalidResult'; $text = 'The server returned an unexpected status.'; $advice = 'Check the supplied values.'
            }
        }
    }

    $unknownOutcome = $Mutation -and $uncertain
    if ($unknownOutcome) { $advice = $unknown }

    $detail = ''
    $body = [string]$Response.Body
    if ($body -and $body -notmatch '\A\s*<') {
        try {
            $parsed = $body | ConvertFrom-Json -ErrorAction Stop
            $found = @()
            if ($parsed -is [string]) { $found = @($parsed) }
            elseif ($parsed) {
                $found = @(@($parsed.Messages | ForEach-Object { $_.Message }) + @($parsed.Message, $parsed.ExceptionMessage, $parsed.error_description) | Where-Object { $_ -is [string] -and $_ })
            }
            $detail = $found -join ' '
        }
        catch {
            $detail = $body
        }
        $detail = Protect-WaspSensitiveText -Text $detail -ApiKey $ApiKey -MaximumLength 500
    }

    $message = "HTTP $status. $text"
    if ($detail) { $message += " Server message: $detail" }
    $message += " $advice"
    return New-WaspErrorRecord -ErrorId $id -Category $category -Operation $Operation -StatusCode $status -Message $message -Recommendation $advice -OutcomeUnknown:$unknownOutcome -CorrelationId (Get-WaspCorrelationId -Header $Response.Headers)
}

function Get-WaspCorrelationId {
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()][System.Collections.IDictionary]$Header)

    if ($Header) {
        foreach ($name in @('x-correlation-id', 'x-request-id', 'request-id', 'x-amz-cf-id')) {
            if ($Header[$name] -and [string]$Header[$name] -match '\A[A-Za-z0-9\-_=+/.:|]{1,200}\z') {
                return [string]$Header[$name]
            }
        }
    }
    return $null
}
