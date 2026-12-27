function New-WaspResultError {
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Only builds an object.')]
    [CmdletBinding()]
    [OutputType([System.Management.Automation.ErrorRecord])]
    param(
        [Parameter(Mandatory)]
        [object[]]$Message,

        [Parameter(Mandatory)]
        [string]$Operation,

        [System.Security.SecureString]$ApiKey,

        [string]$CorrelationId,

        [AllowNull()]
        [object]$Item,

        [string]$ItemName
    )

    $safe = foreach ($entry in $Message) {
        [pscustomobject]@{
            ResultCode     = $entry.ResultCode
            HttpStatusCode = $entry.HttpStatusCode
            FieldName      = Protect-WaspSensitiveText -Text ([string]$entry.FieldName) -ApiKey $ApiKey -MaximumLength 200
            Message        = Protect-WaspSensitiveText -Text ([string]$entry.Message) -ApiKey $ApiKey -MaximumLength 1000
        }
    }
    $safe = @($safe)
    $lines = foreach ($entry in ($safe | Select-Object -First 5)) {
        $text = "[$($entry.ResultCode)] $($entry.Message)"
        if ($entry.FieldName) { $text += " (field: $($entry.FieldName))" }
        $text
    }
    $summary = @($lines) -join ' '
    if ($safe.Count -gt 5) { $summary += " (and $($safe.Count - 5) more)" }
    if ($ItemName) { $summary = "'$ItemName' failed. $summary" }

    $status = 0
    [void][int]::TryParse([string]$safe[0].HttpStatusCode, [ref]$status)
    $category = switch ($status) {
        400 { 'InvalidArgument' }
        403 { 'PermissionDenied' }
        404 { 'ObjectNotFound' }
        422 { 'InvalidData' }
        default { 'InvalidResult' }
    }
    return New-WaspErrorRecord -ErrorId 'WaspApiError' -Category $category -Operation $Operation -StatusCode $status -Message $summary -ApiMessage $safe -CorrelationId $CorrelationId -Item $Item -Recommendation 'Correct the reported values and submit only the failed records again.'
}
