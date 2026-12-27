function Expand-WaspResultList {
    [CmdletBinding()]
    param(
        [AllowNull()]
        [object]$Response,

        [Parameter(Mandatory)]
        [string]$Operation,

        [string[]]$Key = @(),

        [string]$TypeName,

        [switch]$ThrowOnError
    )

    $index = -1
    foreach ($entry in @(if ($Response) { $Response.Data })) {
        $index++
        if ($null -eq $entry) { continue }
        if (-not $entry.PSObject.Properties['HasError'] -or -not $entry.PSObject.Properties['Data']) {
            Add-WaspTypeName -InputObject $entry -TypeName $TypeName
            continue
        }
        $failures = @(Get-WaspEnvelopeError -Envelope $entry)
        if ($failures.Count -gt 0) {
            $name = if ($index -lt $Key.Count) { $Key[$index] } else { "record $($index + 1)" }
            $record = New-WaspResultError -Message $failures -Operation $Operation -Item $name -ItemName $name
            if ($ThrowOnError) { $PSCmdlet.ThrowTerminatingError($record) }
            Write-Error -ErrorRecord $record
        }
        foreach ($item in @($entry.Data)) {
            if ($null -ne $item) { Add-WaspTypeName -InputObject $item -TypeName $TypeName }
        }
    }
}
