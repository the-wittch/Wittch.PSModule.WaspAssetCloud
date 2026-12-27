function Invoke-WaspCheckoutLookup {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Resource,
        [Parameter(Mandatory)][string]$Value,
        [Parameter(Mandatory)][object]$Context,
        [switch]$Raw,
        [switch]$ThrowOnError
    )

    $response = Invoke-WaspApi -Endpoint "public-api/$Resource/checkout-status/$(ConvertTo-WaspPathSegment -Value $Value)" -Method GET -ReadOnly -Context $Context -ThrowOnError:$ThrowOnError
    if ($null -eq $response) { return }
    if ($Raw) { return $response }
    Get-WaspResponseData -Response $response | Format-WaspCheckoutStatus -RequestedId $Value
}
