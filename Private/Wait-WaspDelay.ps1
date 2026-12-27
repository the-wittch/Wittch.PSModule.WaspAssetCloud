function Wait-WaspDelay {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [double]$Seconds
    )

    Start-Sleep -Milliseconds ([int]($Seconds * 1000))
}
