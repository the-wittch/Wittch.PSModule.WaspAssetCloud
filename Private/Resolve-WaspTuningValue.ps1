function Resolve-WaspTuningValue {
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [AllowNull()]
        [object]$Value
    )

    $rule = $script:WaspTuningDefaults[$Name]
    if ($null -eq $Value) {
        return $rule.Default
    }
    $number = 0
    if (-not [int]::TryParse([string]$Value, [ref]$number) -or $number -lt $rule.Minimum -or $number -gt $rule.Maximum) {
        Write-Warning "The configured $Name is not between $($rule.Minimum) and $($rule.Maximum); using $($rule.Default)."
        return $rule.Default
    }
    return $number
}
