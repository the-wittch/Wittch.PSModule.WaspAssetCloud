function Get-WaspEmployee {
    <#
    .SYNOPSIS
        Gets employees, by number or with filtering and paging.
    .DESCRIPTION
        By default calls POST public-api/employees/advancedinfosearch. With -EmployeeNumber it calls
        POST public-api/employees/getemployeesbynumber-v2, which adds custom fields, addresses,
        phone numbers and notes, and reports each number that was not found.

        Needs the Allow Employee permission.

        Without -All or -First, one page is returned and a warning tells you if there is more.
    .PARAMETER EmployeeNumber
        Exact employee numbers to look up.
    .PARAMETER Basic
        Return only the basic fields, using one POST public-api/employees/search/exact request per
        number.
    .PARAMETER Legacy
        Use version 1 of the lookup endpoint (getemployeesbynumber).
    .PARAMETER Filter
        One or more filters from New-WaspFilter, evaluated by the server. Several filters are
        combined with AND; the service does not support OR.
    .PARAMETER SortBy
        Field names to sort by on the server. Sorting keeps pages stable while records change.
    .PARAMETER Descending
        Sort in descending order.
    .PARAMETER All
        Return every matching record, fetching pages as needed.
    .PARAMETER First
        Return at most this many records.
    .PARAMETER Page
        Page to start from. The first page is 1.
    .PARAMETER PageSize
        Records per request (1-500; Wasp recommends 100-500). Defaults to the configured PageSize.
    .PARAMETER FilterTimeZone
        Time zone of the date values in -Filter, as a Windows time zone id such as 'Eastern Standard
        Time'.
    .PARAMETER WorkingSiteId
        Limit results to these internal site ids.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Get-WaspEmployee -EmployeeNumber 'E-100'

        Gets one employee with full detail.
    .EXAMPLE
        Get-WaspEmployee -Filter (New-WaspFilter DepartmentCode eq 'IT') -All

        Lists the employees of one department.
    .INPUTS
        System.String
    .OUTPUTS
        Wasp.Employee
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-advancedinfosearch
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-getemployeesbynumber-v2
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-getemployeesbynumber
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-employees-search-exact
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Read through $PSBoundParameters.')]
    [CmdletBinding(DefaultParameterSetName = 'Query')]
    [OutputType('Wasp.Employee')]
    param(
        [Parameter(Mandatory, ParameterSetName = 'ByNumber', ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string[]]$EmployeeNumber,

        [Parameter(ParameterSetName = 'ByNumber')]
        [switch]$Basic,

        [Parameter(ParameterSetName = 'ByNumber')]
        [switch]$Legacy,

        [Parameter(ParameterSetName = 'Query')]
        [object[]]$Filter,

        [Parameter(ParameterSetName = 'Query')]
        [string[]]$SortBy,

        [Parameter(ParameterSetName = 'Query')]
        [switch]$Descending,

        [Parameter(ParameterSetName = 'Query')]
        [switch]$All,

        [Parameter(ParameterSetName = 'Query')]
        [ValidateRange(1, 2147483647)]
        [int]$First,

        [Parameter(ParameterSetName = 'Query')]
        [ValidateRange(1, 2147483647)]
        [int]$Page,

        [Parameter(ParameterSetName = 'Query')]
        [ValidateRange(1, 500)]
        [int]$PageSize,

        [Parameter(ParameterSetName = 'Query')]
        [string]$FilterTimeZone,

        [Parameter(ParameterSetName = 'Query')]
        [int[]]$WorkingSiteId,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        $keys = New-Object System.Collections.Generic.List[string]
    }

    process {
        foreach ($item in $EmployeeNumber) {
            if (-not [string]::IsNullOrWhiteSpace($item)) { $keys.Add($item.Trim()) }
        }
    }

    end {
        if ($PSCmdlet.ParameterSetName -eq 'Query') {
            Invoke-WaspPagedQuery -Endpoint 'public-api/employees/advancedinfosearch' -Parameter $PSBoundParameters -TypeName 'Wasp.Employee'
            return
        }
        if ($Basic -and $Legacy) { throw '-Basic and -Legacy select different endpoints; use one of them.' }
        if ($Basic) {
            Invoke-WaspSingleLookup -Endpoint 'public-api/employees/search/exact' -Key $keys.ToArray() -BodyBuilder { param($key) @{ EmployeeNumber = $key } } -KeyField 'EmployeeNumber' -Parameter $PSBoundParameters -TypeName 'Wasp.Employee'
            return
        }
        $lookup = @{ Endpoint = 'public-api/employees/getemployeesbynumber-v2' }
        if ($Legacy) {
            $lookup = @{
                Endpoint    = 'public-api/employees/getemployeesbynumber'
                BodyBuilder = { param($chunk) , @($chunk | ForEach-Object { @{ SearchPattern = $_ } }) }
            }
        }
        Invoke-WaspKeyLookup @lookup -Key $keys.ToArray() -Parameter $PSBoundParameters -TypeName 'Wasp.Employee'
    }
}
