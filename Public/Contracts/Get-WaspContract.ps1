function Get-WaspContract {
    <#
    .SYNOPSIS
        Gets contracts by number.
    .DESCRIPTION
        Calls POST public-api/contracts/getcontractsbynumberV2, which returns header information and
        notes. A number that matches no active contract is simply absent from the result.

        Needs the Allow Contract permission. AssetCloud offers no operation that lists every
        contract; use Find-WaspContract to search.
    .PARAMETER ContractNumber
        One or more exact values to look up.
    .PARAMETER IncludeAsset
        Also return the linked asset tags, using one POST public-api/contracts/search/exact request
        per contract. The result has ContractHeader and AssetTags properties.
    .PARAMETER ExcludeNote
        Leave out the notes by calling POST public-api/contracts/getcontractsbynumber.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspContract -ContractNumber 'SUP-2026'

        Gets one contract.
    .EXAMPLE
        (Get-WaspContract -ContractNumber 'SUP-2026' -IncludeAsset).AssetTags

        Lists the assets linked to a contract.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Contract
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-getcontractsbynumberV2
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-getcontractsbynumber
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-contracts-search-exact
    #>
    [CmdletBinding()]
    [OutputType('Wasp.Contract')]
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$ContractNumber,

        [switch]$IncludeAsset,

        [switch]$ExcludeNote,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $keys = New-Object System.Collections.Generic.List[string]
    }

    process {
        foreach ($item in $ContractNumber) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $keys.Add($item.Trim()) }
        }
    }

    end {
        if ($IncludeAsset -and $ExcludeNote) { throw '-IncludeAsset and -ExcludeNote select different endpoints; use one of them.' }
        if ($IncludeAsset) {
            Invoke-WaspSingleLookup -Endpoint 'public-api/contracts/search/exact' -Key $keys.ToArray() -BodyBuilder { param($key) @{ SearchString = $key } } -KeyField 'ContractHeader.ContractNumber' -Parameter $PSBoundParameters -TypeName 'Wasp.ContractDetail'
            return
        }
        $endpoint = if ($ExcludeNote) { 'public-api/contracts/getcontractsbynumber' } else { 'public-api/contracts/getcontractsbynumberV2' }
        # -45004: CONTRACT_RECORD_NOT_FOUND
        Invoke-WaspKeyLookup -Endpoint $endpoint -Key $keys.ToArray() -Parameter $PSBoundParameters -TypeName 'Wasp.Contract' -NoMatchCode -45004
    }
}
