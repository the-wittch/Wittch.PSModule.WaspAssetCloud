function Resolve-WaspAssignee {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [string]$AssigneeType,
        [string]$AssigneeNumber
    )

    if ([string]::IsNullOrWhiteSpace($AssigneeType) -and [string]::IsNullOrWhiteSpace($AssigneeNumber)) { return }
    if ([string]::IsNullOrWhiteSpace($AssigneeType) -or [string]::IsNullOrWhiteSpace($AssigneeNumber)) {
        throw 'AssigneeType and AssigneeNumber must be used together.'
    }
    $Record["${AssigneeType}Number"] = $AssigneeNumber.Trim()
}
