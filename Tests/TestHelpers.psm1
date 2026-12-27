$script:Root = Split-Path $PSScriptRoot -Parent

function Import-WaspTestModule {
    $manifest = Join-Path $script:Root 'Wittch.PSModule.WaspAssetCloud.psd1'
    if (-not (Get-Module Wittch.PSModule.WaspAssetCloud)) { Import-Module $manifest -Global -ErrorAction Stop }
}

function Get-WaspTestInventory {
    [System.IO.File]::ReadAllText((Join-Path $script:Root 'docs/api-inventory.json')) | ConvertFrom-Json
}

function Set-WaspTestEnvironment {
    # Points configuration at a temporary folder on every platform.
    param([string]$Path)
    $env:XDG_CONFIG_HOME = $Path
    $env:LOCALAPPDATA = $Path
    $env:WASP_API_KEY = $null
    $env:WASP_BASE_URL = $null
}

function Connect-WaspTestTenant {
    param([string]$Key = 'unit-test-key-0001')
    $secure = New-Object System.Security.SecureString
    foreach ($character in $Key.ToCharArray()) { $secure.AppendChar($character) }
    Connect-WaspAssetCloud -BaseUrl 'https://unittest.waspassetcloud.com' -ApiKey $secure | Out-Null
}

function New-WaspTestResponse {
    param($Data, [int]$StatusCode = 200, [hashtable]$Headers = @{}, $Messages = @(), [switch]$HasError, [long]$Total = 0, [string]$Body)
    if (-not $PSBoundParameters.ContainsKey('Body')) {
        $envelope = [ordered]@{
            Data = $Data; Messages = @($Messages); BatchNumber = 7; HasError = [bool]$HasError; HasHttpError = $false
            HasMessage = @($Messages).Count -gt 0; HasSuccessWithMoreDataRemaining = $false; TotalRecordsLongCount = $Total
        }
        $Body = ConvertTo-Json -InputObject $envelope -Depth 12 -Compress
    }
    [pscustomobject]@{ StatusCode = $StatusCode; Headers = $Headers; Body = $Body }
}

function ConvertTo-WaspTestText {
    # Canonical text of a JSON value, so bodies can be compared regardless of key order.
    param($Value)
    if ($null -eq $Value) { return 'null' }
    # Windows PowerShell keeps JSON dates as text; PowerShell 7 converts them.
    if ($Value -is [string] -and $Value -match '\A\d{4}-\d{2}-\d{2}T\d{2}:') { $Value = [datetime]::Parse($Value, [cultureinfo]::InvariantCulture, 'RoundtripKind') }
    if ($Value -is [string]) { return '"' + $Value + '"' }
    if ($Value -is [bool]) { return ([string]$Value).ToLowerInvariant() }
    if ($Value -is [datetime]) { return '"' + $Value.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ') + '"' }
    if ($Value -is [ValueType]) { return ([decimal]$Value).ToString('0.############', [cultureinfo]::InvariantCulture) }
    if ($Value -is [System.Collections.IDictionary]) { $Value = [pscustomobject]$Value }
    if ($Value -is [System.Management.Automation.PSCustomObject]) {
        $names = [string[]]@($Value.PSObject.Properties | ForEach-Object { $_.Name })
        [array]::Sort($names, [System.StringComparer]::Ordinal)
        return '{' + (@($names | ForEach-Object { '"' + $_ + '":' + (ConvertTo-WaspTestText $Value.$_) }) -join ',') + '}'
    }
    return '[' + (@(foreach ($item in $Value) { ConvertTo-WaspTestText $item }) -join ',') + ']'
}

function Compare-WaspTestShape {
    # Returns every place where Actual uses a field or JSON type that the documented sample does not have.
    param($Actual, $Sample, [string]$Path = '$', [string[]]$Extra = @())
    if ($null -eq $Actual -or $null -eq $Sample) { return }
    $kind = {
        param($v)
        if ($v -is [string] -or $v -is [datetime]) { 'string' } elseif ($v -is [bool]) { 'bool' } elseif ($v -is [ValueType]) { 'number' }
        elseif ($v -is [System.Management.Automation.PSCustomObject]) { 'object' } else { 'array' }
    }
    $a = & $kind $Actual
    $s = & $kind $Sample
    if ($s -eq 'object' -and @($Sample.PSObject.Properties).Count -eq 0) { return }
    if ($a -ne $s) { return "${Path}: $a instead of $s" }
    if ($a -eq 'array') {
        if (@($Sample).Count -gt 0) { foreach ($item in $Actual) { Compare-WaspTestShape $item @($Sample)[0] "$Path[]" $Extra } }
    }
    elseif ($a -eq 'object') {
        $dictionary = @($Sample.PSObject.Properties | ForEach-Object { $_.Name }) -contains 'sample string 1'
        foreach ($property in $Actual.PSObject.Properties) {
            $match = if ($dictionary) { $Sample.PSObject.Properties['sample string 1'] } else { $Sample.PSObject.Properties | Where-Object { $_.Name -ceq $property.Name } }
            if ($match) { Compare-WaspTestShape $property.Value $match.Value "$Path.$($property.Name)" $Extra }
            elseif ($property.Name -cnotin $Extra) { "$Path.$($property.Name): not documented" }
        }
    }
}

function Compare-WaspTestSubset {
    # Returns differences, ignoring fields of Record that are missing from Sent and listed in Ignore.
    param($Sent, $Record, [string[]]$Ignore, [string]$Path = '$')
    if ($Sent -is [System.Management.Automation.PSCustomObject]) {
        $names = @($Sent.PSObject.Properties | ForEach-Object { $_.Name })
        foreach ($name in $names) { Compare-WaspTestSubset $Sent.$name $Record.$name $Ignore "$Path.$name" }
        foreach ($property in $Record.PSObject.Properties) {
            if ($property.Name -notin $names -and $property.Name -notin $Ignore -and $null -ne $property.Value -and @($property.Value).Count -gt 0) { "$Path.$($property.Name): not sent" }
        }
    }
    elseif ($Sent -is [array]) {
        if ($Record -isnot [array] -or $Sent.Count -ne $Record.Count) { return "${Path}: different list" }
        for ($i = 0; $i -lt $Sent.Count; $i++) { Compare-WaspTestSubset $Sent[$i] $Record[$i] $Ignore "$Path[$i]" }
    }
    elseif ((ConvertTo-WaspTestText $Sent) -cne (ConvertTo-WaspTestText $Record)) { "${Path}: $Sent instead of $Record" }
}

Export-ModuleMember -Function *
