function Get-WaspTransactionNote {
    <#
    .SYNOPSIS
        Gets the notes of transactions returned by Get-WaspTransactionHistory -ForNotes.
    .DESCRIPTION
        Calls POST public-api/transactions/grid-query/history-notes-public-api. Returns the first note of
        each transaction. The identifiers expire 8 minutes after the history was fetched, so request
        the notes right away.
    .PARAMETER TransactionUniqueIdentifier
        Identifiers from the TransactionUniqueIdentitifer property (spelled this way by the API).
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspTransactionHistory -ForNotes -First 50 | Get-WaspTransactionNote

        Gets the notes of 50 transactions.
    .INPUTS
        System.String, or objects with a TransactionUniqueIdentitifer property.
    .OUTPUTS
        Wasp.TransactionNote
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-transactions-grid-query-history-notes-public-api
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding()]
    [OutputType('Wasp.TransactionNote')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('TransactionUniqueIdentitifer')]
        [string[]]$TransactionUniqueIdentifier,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $keys = New-Object System.Collections.Generic.List[string]
    }

    process {
        foreach ($item in $TransactionUniqueIdentifier) { $keys.Add($item) }
    }

    end {
        Invoke-WaspKeyLookup -Endpoint 'public-api/transactions/grid-query/history-notes-public-api' -Key $keys.ToArray() -Parameter $PSBoundParameters -TypeName 'Wasp.TransactionNote'
    }
}
