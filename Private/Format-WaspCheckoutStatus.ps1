function Format-WaspCheckoutStatus {
    # 1.0 read EmployeeName, CustomerName and CheckOutDate, which the API does not return.
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [object]$Item,

        [string]$RequestedId
    )

    process {
        $name = $null
        $number = $null
        foreach ($type in @('Employee', 'Customer', 'Vendor')) {
            if ($number -or $name) { break }
            $number = $Item."${type}Number"
            $parts = @(@($Item."${type}FirstName", $Item."${type}LastName") | Where-Object { $_ })
            $name = if ($parts.Count -gt 0) { $parts -join ' ' } else { $Item."${type}Name" }
        }

        [pscustomobject]@{
            PSTypeName       = 'Wasp.CheckoutStatus'
            RequestedId      = $RequestedId
            AssetTag         = $Item.AssetTag
            AssetDescription = $Item.AssetDescription
            Quantity         = $Item.Quantity
            SiteName         = $Item.SiteName
            LocationCode     = $Item.LocationCode
            AssigneeName     = $name
            AssigneeNumber   = $number
            CheckOutDate     = $Item.CheckOutDate
            DueDate          = $Item.DueDate
            Raw              = $Item
        }
    }
}
