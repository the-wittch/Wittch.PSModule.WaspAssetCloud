function ConvertFrom-WaspResponse {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [object]$Response,

        [Parameter(Mandatory)]
        [string]$Operation,

        [switch]$Mutation
    )

    $body = [string]$Response.Body
    if ([string]::IsNullOrWhiteSpace($body)) {
        if ($Response.StatusCode -ne 204) {
            Write-Warning "${Operation}: the server accepted the request (HTTP $($Response.StatusCode)) but returned no details."
        }
        return [pscustomobject]@{ Data = $null; Messages = @(); HasError = $false }
    }

    $consequence = if ($Mutation) { 'The change was probably applied; check AssetCloud before repeating it.' } else { 'Check that the BaseUrl is an AssetCloud tenant.' }
    $problem = @{
        Operation      = $Operation
        StatusCode     = $Response.StatusCode
        Category       = 'InvalidResult'
        Recommendation = $consequence
        OutcomeUnknown = [bool]$Mutation
        CorrelationId  = Get-WaspCorrelationId -Header $Response.Headers
    }
    if ($body -match '\A\s*<') {
        return New-WaspErrorRecord @problem -ErrorId 'WaspUnexpectedContentType' -Message "The server returned a web page instead of JSON. $consequence"
    }
    try {
        $parsed = $body | ConvertFrom-Json -ErrorAction Stop
    }
    catch {
        return New-WaspErrorRecord @problem -ErrorId 'WaspMalformedResponse' -Message "The server returned JSON that could not be read. $consequence"
    }
    if ($parsed -isnot [System.Management.Automation.PSCustomObject] -or -not $parsed.PSObject.Properties['HasError']) {
        return New-WaspErrorRecord @problem -ErrorId 'WaspUnexpectedResponse' -Message "The server returned JSON that is not an AssetCloud result. $consequence"
    }
    return $parsed
}
