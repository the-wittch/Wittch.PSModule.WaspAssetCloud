function ConvertTo-WaspDictionaryRecord {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [AllowNull()]
        [object]$InputObject,

        [switch]$IncludeEmpty
    )

    if ($null -eq $InputObject -or $InputObject -is [string] -or $InputObject -is [ValueType] -or
        ($InputObject -is [System.Collections.IList])) {
        throw 'Expected a hashtable or an object with named properties.'
    }
    $source = if ($InputObject -is [System.Collections.IDictionary]) { [pscustomobject]$InputObject } else { $InputObject }
    $record = [ordered]@{}
    foreach ($property in $source.PSObject.Properties) {
        $blank = $null -eq $property.Value -or ($property.Value -is [string] -and [string]::IsNullOrWhiteSpace($property.Value))
        if (-not $blank) { $record[$property.Name] = $property.Value }
        elseif ($IncludeEmpty) { $record[$property.Name] = $null }
    }
    if ($record.Count -eq 0) { throw 'The record has no values.' }
    return $record
}

function Get-WaspRecordLabel {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][int]$Position
    )

    foreach ($name in @('AssetTag', 'AssetSerialNumber', 'EmployeeNumber', 'CustomerNumber')) {
        if ($Record.Contains($name) -and $Record[$name]) { return [string]$Record[$name] }
    }
    return "record $Position"
}
