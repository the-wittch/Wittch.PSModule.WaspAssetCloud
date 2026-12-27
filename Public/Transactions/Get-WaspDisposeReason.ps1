function Get-WaspDisposeReason {
    <#
    .SYNOPSIS
        Lists the active dispose reasons.
    .DESCRIPTION
        Calls GET public-api/transactions/dispose/reasons. Needs the Allow Dispose Reason permission.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspDisposeReason

        Lists the reasons that Invoke-WaspAssetDisposal accepts.
    .INPUTS
        None
    .OUTPUTS
        System.String
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=GET-public-api-transactions-dispose-reasons
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [switch]$ThrowOnError,

        [switch]$Raw
    )

    $response = Invoke-WaspApi -Endpoint 'public-api/transactions/dispose/reasons' -Method GET -ReadOnly -ThrowOnError:$ThrowOnError
    if ($Raw) { return $response }
    Get-WaspResponseData -Response $response
}
