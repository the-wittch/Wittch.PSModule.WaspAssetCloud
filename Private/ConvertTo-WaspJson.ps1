function ConvertTo-WaspJson {
    # ConvertTo-Json on 5.1 unwraps one-item arrays and writes dates as /Date(n)/.
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowNull()]
        [AllowEmptyCollection()]
        [object]$InputObject
    )

    $normalised = ConvertTo-WaspJsonValue -Value $InputObject -Depth 0
    if ($null -eq $normalised) {
        return 'null'
    }
    return ConvertTo-Json -InputObject $normalised -Depth ($script:WaspMaximumJsonDepth + 2) -Compress
}

function ConvertTo-WaspJsonValue {
    [CmdletBinding()]
    param(
        [AllowNull()]
        [AllowEmptyCollection()]
        [object]$Value,

        [int]$Depth
    )

    if ($Depth -gt $script:WaspMaximumJsonDepth) {
        throw "The request is nested more than $($script:WaspMaximumJsonDepth) levels deep and would be truncated. Check it for circular references."
    }
    if ($null -eq $Value -or $Value -is [System.DBNull]) {
        return $null
    }
    # 5.1 serializes PSObject-wrapped arrays as {"value":[...],"Count":n}.
    if ($Value -is [psobject] -and $Value.PSObject.BaseObject -isnot [System.Management.Automation.PSCustomObject]) {
        $Value = $Value.PSObject.BaseObject
    }

    if ($Value -is [string] -or $Value -is [bool]) { return $Value }
    if ($Value -is [char] -or $Value -is [guid] -or $Value -is [uri]) { return $Value.ToString() }
    if ($Value -is [System.Management.Automation.SwitchParameter]) { return $Value.IsPresent }
    if ($Value -is [enum]) { return [int64]$Value }
    if ($Value -is [datetime]) {
        return $Value.ToString('yyyy-MM-ddTHH:mm:ss.fffK', [cultureinfo]::InvariantCulture)
    }
    if ($Value -is [System.DateTimeOffset]) {
        return $Value.ToString('yyyy-MM-ddTHH:mm:ss.fffzzz', [cultureinfo]::InvariantCulture)
    }
    if ($Value -is [double] -or $Value -is [single]) {
        if ([double]::IsNaN($Value) -or [double]::IsInfinity($Value)) {
            throw 'NaN and infinity cannot be sent as JSON numbers.'
        }
        return $Value
    }
    if ($Value -is [ValueType]) { return $Value }
    if ($Value -is [byte[]]) { return [System.Convert]::ToBase64String($Value) }
    if ($Value -is [System.Security.SecureString] -or $Value -is [pscredential]) {
        throw 'Credentials cannot be placed in a request body.'
    }

    if ($Value -is [System.Collections.IDictionary]) {
        $result = [ordered]@{}
        foreach ($key in $Value.Keys) {
            $result[[string]$key] = ConvertTo-WaspJsonValue -Value $Value[$key] -Depth ($Depth + 1)
        }
        return $result
    }
    if ($Value -is [System.Collections.IEnumerable]) {
        $list = New-Object System.Collections.Generic.List[object]
        foreach ($item in $Value) {
            $list.Add((ConvertTo-WaspJsonValue -Value $item -Depth ($Depth + 1)))
        }
        return , $list.ToArray()
    }

    $result = [ordered]@{}
    foreach ($property in $Value.PSObject.Properties) {
        if ($property.MemberType -in @('NoteProperty', 'Property')) {
            $result[$property.Name] = ConvertTo-WaspJsonValue -Value $property.Value -Depth ($Depth + 1)
        }
    }
    return $result
}
