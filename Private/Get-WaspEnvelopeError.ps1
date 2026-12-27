function Get-WaspEnvelopeError {
    # Wasp returns errors with HTTP 200. Negative result codes are failures, positive ones are not.
    [CmdletBinding()]
    param(
        [AllowNull()]
        [object]$Envelope
    )

    if ($null -eq $Envelope -or -not ($Envelope.HasError -eq $true -or $Envelope.HasHttpError -eq $true)) {
        return
    }
    $failing = @($Envelope.Messages | Where-Object { $null -ne $_ -and (Test-WaspFailureMessage -Message $_) })
    if ($failing.Count -eq 0) {
        $failing = @($Envelope.Messages | Where-Object { $null -ne $_ })
    }
    if ($failing.Count -eq 0) {
        $failing = @([pscustomobject]@{ ResultCode = -1; Message = 'The server reported an error without any details.'; HttpStatusCode = $null; FieldName = $null })
    }
    return $failing
}

function Test-WaspFailureMessage {
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [AllowNull()]
        [object]$Message
    )

    if ($null -eq $Message) { return $false }
    $code = 0
    if ($null -ne $Message.ResultCode -and [int]::TryParse([string]$Message.ResultCode, [ref]$code)) {
        return $code -lt 0
    }
    $status = 0
    return [int]::TryParse([string]$Message.HttpStatusCode, [ref]$status) -and $status -ge 400
}
