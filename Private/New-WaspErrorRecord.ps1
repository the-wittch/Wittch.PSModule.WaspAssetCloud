function New-WaspErrorRecord {
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Only builds an object.')]
    [CmdletBinding()]
    [OutputType([System.Management.Automation.ErrorRecord])]
    param(
        [Parameter(Mandatory)][string]$ErrorId,
        [Parameter(Mandatory)][string]$Message,
        [System.Management.Automation.ErrorCategory]$Category = 'NotSpecified',
        [string]$Operation,
        [int]$StatusCode,
        [object[]]$ApiMessage = @(),
        [string]$CorrelationId,
        [string]$Recommendation,
        [switch]$OutcomeUnknown,
        [AllowNull()][object]$Item
    )

    $target = [pscustomobject]@{
        PSTypeName     = 'Wasp.ApiError'
        ErrorId        = $ErrorId
        Operation      = $Operation
        StatusCode     = $(if ($StatusCode) { $StatusCode } else { $null })
        ApiMessages    = $ApiMessage
        CorrelationId  = $CorrelationId
        Recommendation = $Recommendation
        OutcomeUnknown = [bool]$OutcomeUnknown
        InputRecord    = $Item
    }

    $text = $Message
    if ($Operation) { $text = "${Operation}: $text" }
    $exception = New-Object System.InvalidOperationException($text)
    $record = New-Object System.Management.Automation.ErrorRecord($exception, $ErrorId, $Category, $target)
    if ($Recommendation) {
        $record.ErrorDetails = New-Object System.Management.Automation.ErrorDetails($text)
        $record.ErrorDetails.RecommendedAction = $Recommendation
    }
    return $record
}
