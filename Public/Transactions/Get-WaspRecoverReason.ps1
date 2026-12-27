function Get-WaspRecoverReason {
    <#
    .SYNOPSIS
        Lists the active recover reasons.
    .DESCRIPTION
        Calls GET public-api/transactions/recover/reasons. Reasons are listed in their configured order.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspRecoverReason

        Lists the reasons that Restore-WaspAsset accepts.
    .INPUTS
        None
    .OUTPUTS
        System.String
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-transactions-recover-reasons
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [switch]$ThrowOnError,

        [switch]$Raw
    )

    $response = Invoke-WaspApi -Endpoint 'public-api/transactions/recover/reasons' -Method GET -ReadOnly -ThrowOnError:$ThrowOnError
    if ($Raw) { return $response }
    Get-WaspResponseData -Response $response
}
