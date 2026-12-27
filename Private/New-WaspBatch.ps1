function New-WaspBatch {
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Only builds an object.')]
    [CmdletBinding()]
    param()

    return [pscustomobject]@{
        Records      = New-Object System.Collections.Generic.List[object]
        WarnedColumn = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    }
}

function Add-WaspBatchRecord {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Batch,
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][object]$Body,

        [string[]]$ApplicableField
    )

    $Batch.Records.Add([pscustomobject]@{ Name = $Name; Body = $Body; ApplicableField = $ApplicableField })
}

function Write-WaspInputError {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][System.Management.Automation.ErrorRecord]$ErrorRecord,
        [AllowNull()][object]$InputObject,
        [switch]$ThrowOnError
    )

    $record = New-WaspErrorRecord -ErrorId 'WaspInvalidInput' -Category InvalidData -Message "$($ErrorRecord.Exception.Message) The record was not sent." -Item $InputObject -Recommendation 'Correct the record and submit it again.'
    if ($ThrowOnError) { throw $record }
    Write-Error -ErrorRecord $record
}
