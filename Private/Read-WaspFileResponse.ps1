function Read-WaspFileResponse {
    # Streaming endpoints can return a JSON error with HTTP 200.
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [System.Collections.IDictionary]$Header
    )

    $file = Get-Item -LiteralPath $Path -Force
    if ([string]$Header['content-type'] -match 'json' -and $file.Length -lt 1MB) {
        try {
            $parsed = [System.IO.File]::ReadAllText($Path) | ConvertFrom-Json -ErrorAction Stop
        }
        catch {
            $parsed = $null
        }
        if ($parsed -is [System.Management.Automation.PSCustomObject] -and $parsed.PSObject.Properties['HasError'] -and $parsed.PSObject.Properties['Messages'] -and $parsed.HasError -eq $true) {
            return $parsed
        }
    }
    return [pscustomobject]@{ Data = $Path; Messages = @(); HasError = $false }
}
