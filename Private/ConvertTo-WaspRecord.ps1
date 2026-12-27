function ConvertTo-WaspRecord {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Model,

        [AllowNull()]
        [object]$InputObject,

        [System.Collections.IDictionary]$Parameter = @{},

        [string[]]$Required = @(),

        [System.Collections.IDictionary]$Default = @{},

        [switch]$IncludeEmpty,

        [System.Collections.Generic.HashSet[string]]$WarnedColumn
    )

    $schema = Get-WaspModelSchema -Model $Model
    $record = [ordered]@{}

    if ($null -ne $InputObject) {
        if ($InputObject -is [string] -or $InputObject -is [ValueType]) {
            throw "Expected an object with $Model properties, but received the value '$InputObject'."
        }
        $source = if ($InputObject -is [System.Collections.IDictionary]) { [pscustomobject]$InputObject } else { $InputObject }
        if ($source.PSObject.TypeNames -contains 'Wasp.Asset' -and $source.Raw) {
            $source = $source.Raw
        }

        foreach ($property in $source.PSObject.Properties) {
            $field = $schema.PSObject.Properties[$property.Name]
            if (-not $field) {
                if ($WarnedColumn -and $WarnedColumn.Add($property.Name)) {
                    Write-Warning "Ignored '$($property.Name)': it is not a documented $Model field."
                }
                continue
            }
            if ($field.Value.ReadOnly) { continue }
            $blank = $null -eq $property.Value -or ($property.Value -is [string] -and [string]::IsNullOrWhiteSpace($property.Value))
            if ($blank) {
                if ($IncludeEmpty) { $record[$field.Name] = $null }
                continue
            }
            $record[$field.Name] = ConvertTo-WaspFieldValue -Name $field.Name -Type $field.Value.Type -Value $property.Value -IncludeEmpty:$IncludeEmpty
        }
    }

    foreach ($name in $Parameter.Keys) {
        if ($name -eq 'CustomField') { $target = 'CustomFields' } else { $target = $name }
        $field = $schema.PSObject.Properties[$target]
        if ($field -and -not $field.Value.ReadOnly) {
            $record[$field.Name] = ConvertTo-WaspFieldValue -Name $field.Name -Type $field.Value.Type -Value $Parameter[$name] -IncludeEmpty
        }
    }
    foreach ($name in $Default.Keys) {
        if (-not $record.Contains($name)) { $record[$name] = $Default[$name] }
    }

    $missing = @($Required | Where-Object { -not $record.Contains($_) -or $null -eq $record[$_] -or ($record[$_] -is [string] -and [string]::IsNullOrWhiteSpace($record[$_])) })
    if ($missing.Count -gt 0) {
        throw "Missing required value: $($missing -join ', ')."
    }
    return $record
}

function ConvertTo-WaspFieldValue {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Type,
        [AllowNull()][AllowEmptyString()][AllowEmptyCollection()][object]$Value,
        [switch]$IncludeEmpty
    )

    if ($null -eq $Value) { return $null }
    $invariant = [cultureinfo]::InvariantCulture

    if ($Type -eq 'custom') {
        return , @(ConvertTo-WaspCustomField -Value $Value)
    }
    if ($Type.StartsWith('model[]:')) {
        $model = $Type.Substring(8)
        if ($Value -is [string]) { throw "$Name must be a list of objects, not text." }
        return , @(foreach ($item in @($Value)) { ConvertTo-WaspRecord -Model $model -InputObject $item -IncludeEmpty:$IncludeEmpty -WarnedColumn (New-Object 'System.Collections.Generic.HashSet[string]') })
    }
    if ($Type.StartsWith('model:')) {
        return ConvertTo-WaspRecord -Model $Type.Substring(6) -InputObject $Value -IncludeEmpty:$IncludeEmpty -WarnedColumn (New-Object 'System.Collections.Generic.HashSet[string]')
    }

    switch ($Type) {
        'string' {
            if ($Value -is [System.Collections.ICollection]) { throw "$Name must be a single text value." }
            return [System.Convert]::ToString($Value, $invariant)
        }
        'string[]' {
            return , @(foreach ($item in @($Value)) { [string]$item })
        }
        'bool' {
            if ($Value -is [bool]) { return $Value }
            if ($Value -is [System.Management.Automation.SwitchParameter]) { return $Value.IsPresent }
            switch -Regex (([string]$Value).Trim()) {
                '\A(true|yes|1)\z' { return $true }
                '\A(false|no|0)\z' { return $false }
            }
            throw "$Name must be true or false, not '$Value'."
        }
        'int' {
            $number = [long]0
            if ([long]::TryParse([System.Convert]::ToString($Value, $invariant).Trim(), [System.Globalization.NumberStyles]::AllowLeadingSign, $invariant, [ref]$number)) { return $number }
            throw "$Name must be a whole number, not '$Value'."
        }
        'decimal' {
            if ($Value -is [decimal]) { return $Value }
            # Without this, '1,5' parses as 15.
            $number = [decimal]0
            if ([decimal]::TryParse([System.Convert]::ToString($Value, $invariant).Trim(), [System.Globalization.NumberStyles]::Float, $invariant, [ref]$number)) { return $number }
            throw "$Name must be a number with '.' as the decimal separator, not '$Value'."
        }
        'date' {
            if ($Value -is [datetime] -or $Value -is [System.DateTimeOffset]) { return $Value }
            $text = ([string]$Value).Trim()
            $date = [datetime]::MinValue
            if ($text -match '\A\d{4}-\d{2}-\d{2}') {
                if ([datetime]::TryParse($text, $invariant, [System.Globalization.DateTimeStyles]::RoundtripKind, [ref]$date)) { return $date }
            }
            elseif ([datetime]::TryParse($text, [cultureinfo]::CurrentCulture, [System.Globalization.DateTimeStyles]::None, [ref]$date)) {
                return $date
            }
            throw "$Name must be a date such as 2026-01-31, not '$Value'."
        }
        'bytes' {
            if ($Value -is [byte[]]) { return , $Value }
            if ($Value -is [string]) {
                try { return , [System.Convert]::FromBase64String($Value) } catch { throw "$Name must be Base64 text." }
            }
            throw "$Name must be a byte array or Base64 text."
        }
        default { return , $Value }
    }
}

function ConvertTo-WaspCustomField {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [object]$Value
    )

    if ($Value -is [System.Collections.IDictionary]) {
        foreach ($label in $Value.Keys) {
            $entry = [ordered]@{ DcfLabel = [string]$label }
            $item = $Value[$label]
            if ($item -is [psobject]) { $item = $item.PSObject.BaseObject }
            if ($item -is [datetime] -or $item -is [System.DateTimeOffset]) { $entry['DcfDateValue'] = $item }
            elseif ($item -is [ValueType] -and $item -isnot [bool] -and $item -isnot [char] -and $item -isnot [guid]) { $entry['DcfNumberValue'] = [decimal]$item }
            elseif ($null -eq $item) { $entry['DcfTextValue'] = $null }
            else { $entry['DcfTextValue'] = [string]$item }
            $entry
        }
        return
    }
    if ($Value -is [string]) {
        throw 'CustomFields must be a hashtable such as @{ ''Asset Status'' = ''In use'' } or a list of custom field objects. Text from a CSV file cannot be used.'
    }
    foreach ($item in @($Value)) {
        $source = if ($item -is [System.Collections.IDictionary]) { [pscustomobject]$item } else { $item }
        if ([string]::IsNullOrWhiteSpace([string]$source.DcfLabel)) {
            throw 'Every custom field needs a DcfLabel.'
        }
        $entry = [ordered]@{ DcfLabel = [string]$source.DcfLabel }
        foreach ($name in @('DcfTextValue', 'DcfNumberValue', 'DcfDateValue')) {
            if ($null -ne $source.$name) { $entry[$name] = $source.$name }
        }
        $entry
    }
}
