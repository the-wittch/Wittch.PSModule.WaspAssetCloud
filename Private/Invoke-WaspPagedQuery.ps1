function Invoke-WaspPagedQuery {
    # The server may cap PageSize, so a short page is not always the last one.
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Endpoint,

        [Parameter(Mandatory)]
        [System.Collections.IDictionary]$Parameter,

        [string]$TypeName,

        [System.Collections.IDictionary]$SimpleBody
    )

    $context = Get-WaspContext
    $all = [bool]$Parameter['All']
    $limit = if ($Parameter.ContainsKey('First')) { [int]$Parameter['First'] } else { 0 }
    $page = if ($Parameter.ContainsKey('Page')) { [int]$Parameter['Page'] } else { 1 }
    $pageSize = if ($Parameter.ContainsKey('PageSize')) { [int]$Parameter['PageSize'] } else { $context.PageSize }
    if ($limit -gt 0 -and $limit -lt $pageSize -and -not $Parameter.ContainsKey('PageSize')) { $pageSize = $limit }

    $body = if ($SimpleBody) { $SimpleBody } else { New-WaspSearchBody -Parameter $Parameter }
    $body['PageSize'] = $pageSize

    $emitted = 0
    $received = [long](($page - 1) * $pageSize)
    $total = [long]0
    $previous = $null

    while ($true) {
        $body['PageNumber'] = $page
        if (-not $SimpleBody -and $total -gt 0) {
            $body['TotalCountFromPriorFetch'] = $total
        }
        $response = Invoke-WaspApi -Endpoint $Endpoint -Method POST -Body $body -ReadOnly -Context $context -ThrowOnError:([bool]$Parameter['ThrowOnError'])
        if ($null -eq $response) { return }
        if ($Parameter['Raw']) {
            $response
        }

        $rows = @(Get-WaspResponseData -Response $response)
        if ($rows.Count -eq 0) { return }

        # Stops if the server ignores PageNumber.
        $fingerprint = ConvertTo-Json -InputObject @($rows[0], $rows[$rows.Count - 1], $rows.Count) -Depth 6 -Compress
        if ($fingerprint -eq $previous) {
            $record = New-WaspErrorRecord -ErrorId 'WaspRepeatedPage' -Category InvalidResult -Operation "POST $Endpoint" -Message "Page $page repeated the previous page, so paging was stopped. The results may be incomplete." -Recommendation 'Add -SortBy so the server returns pages in a stable order.'
            if ($Parameter['ThrowOnError']) { $PSCmdlet.ThrowTerminatingError($record) }
            Write-Error -ErrorRecord $record
            return
        }
        $previous = $fingerprint

        foreach ($row in $rows) {
            if (-not $Parameter['Raw']) {
                Add-WaspTypeName -InputObject $row -TypeName $TypeName
            }
            $emitted++
            if ($limit -gt 0 -and $emitted -ge $limit) { return }
        }

        $received += $rows.Count
        if ($response.TotalRecordsLongCount -gt 0) { $total = [long]$response.TotalRecordsLongCount }
        $more = $response.HasSuccessWithMoreDataRemaining -eq $true -or $rows.Count -ge $pageSize
        if ($total -gt 0) {
            $more = $received -lt $total -or $response.HasSuccessWithMoreDataRemaining -eq $true
        }
        if ($response.HasError -eq $true -or -not $more) { return }
        if (-not $all -and $limit -eq 0) {
            $suffix = if ($total -gt 0) { " of $total" } else { '' }
            Write-Warning "Only page $page ($($rows.Count) records$suffix) was returned. Use -All for everything, or -First / -Page to choose."
            return
        }
        $page++
    }
}
