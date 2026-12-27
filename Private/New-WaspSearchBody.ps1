function New-WaspSearchBody {
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Only builds an object.')]
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [System.Collections.IDictionary]$Parameter
    )

    $body = [ordered]@{
        IgnoreAttachments = -not [bool]$Parameter['IncludeAttachment']
        IgnoreGeoLocation = -not [bool]$Parameter['IncludeGeoLocation']
    }

    if ($Parameter.ContainsKey('SortBy')) {
        $direction = if ($Parameter['Descending']) { 'desc' } else { 'asc' }
        $body['Sort'] = @(foreach ($field in $Parameter['SortBy']) { [ordered]@{ Field = $field; Dir = $direction } })
    }
    elseif ($Parameter['Descending']) {
        throw '-Descending needs -SortBy.'
    }

    if ($Parameter.ContainsKey('Filter')) {
        $filters = @(foreach ($entry in $Parameter['Filter']) { ConvertTo-WaspFilter -InputObject $entry })
        # The API accepts either a single filter or "filters", not both.
        $body['Filter'] = if ($filters.Count -eq 1) { $filters[0] } else { [ordered]@{ logic = 'and'; filters = $filters } }
    }
    if ($Parameter.ContainsKey('FilterTimeZone')) {
        $body['ClientUtcOffset'] = [ordered]@{ Id = $Parameter['FilterTimeZone'] }
    }
    if ($Parameter.ContainsKey('WorkingSiteId')) {
        $body['WorkingSiteIdCsvList'] = @($Parameter['WorkingSiteId']) -join ','
    }
    return $body
}

function ConvertTo-WaspFilter {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [object]$InputObject
    )

    $source = if ($InputObject -is [System.Collections.IDictionary]) { [pscustomobject]$InputObject } else { $InputObject }
    foreach ($name in $source.PSObject.Properties.Name) {
        if ($name -notin @('Field', 'Operator', 'Value')) {
            throw "A filter has only Field, Operator and Value; '$name' is not supported. Build filters with New-WaspFilter."
        }
    }
    if ([string]::IsNullOrWhiteSpace([string]$source.Field)) {
        throw 'A filter needs a Field. Build filters with New-WaspFilter.'
    }
    $operator = if ($source.Operator) { [string]$source.Operator } else { 'eq' }
    if ($operator -notin $script:WaspFilterOperators) {
        throw "Filter operator '$operator' is not supported. Use one of: $($script:WaspFilterOperators -join ', ')."
    }
    return [ordered]@{
        field    = [string]$source.Field
        operator = $operator.ToLowerInvariant()
        value    = $source.Value
    }
}
