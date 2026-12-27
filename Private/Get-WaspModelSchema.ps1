function Get-WaspModelSchema {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Model
    )

    if (-not $script:WaspModelSchema) {
        $path = Join-Path (Join-Path $script:WaspModuleRoot 'Data') 'RequestModels.json'
        $script:WaspModelSchema = [System.IO.File]::ReadAllText($path) | ConvertFrom-Json
    }
    $schema = $script:WaspModelSchema.$Model
    if (-not $schema) {
        throw "Unknown request model '$Model'."
    }
    return $schema
}
