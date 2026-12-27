function Add-WaspTypeName {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [object]$InputObject,

        [string]$TypeName
    )

    if ($TypeName -and $InputObject -is [System.Management.Automation.PSCustomObject]) {
        $InputObject.PSObject.TypeNames.Insert(0, $TypeName)
    }
    return $InputObject
}
