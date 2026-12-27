function Add-WaspAttachment {
    <#
    .SYNOPSIS
        Uploads files and attaches them to records.
    .DESCRIPTION
        Files for the same records are sent together. One group uses POST
        public-api/attachments/uplodAttachmentsForForms; several groups use POST
        public-api/attachments/uplodBatchAttachmentsForForms (both spelled this way by the API).

        Files are read only when they are sent and are encoded as Base64, so a request needs more memory
        than the files themselves. Needs the Edit permission of the form.
    .PARAMETER Path
        One or more files to upload.
    .PARAMETER AssociatedTag
        Records to attach the files to, such as asset tags or employee numbers.
    .PARAMETER FormType
        Kind of record.
    .PARAMETER AttachmentType
        Kind of file. By default images are recognized by their extension and anything else is Unknown.
    .PARAMETER SetDefault
        Make the file the default attachment of the record.
    .PARAMETER BatchSize
        Groups per request (1-500, the documented maximum). Default 10, because files can be large.
    .PARAMETER ThrowOnError
        Stop with a terminating error at the first failure instead of writing non-terminating errors.
    .PARAMETER Raw
        Return the unmodified API response.
    .EXAMPLE
        Add-WaspAttachment -Path .\Invoice.pdf -AssociatedTag 'LAPTOP-001' -FormType Asset -WhatIf

        Previews attaching one file to one asset.
    .EXAMPLE
        Import-Csv .\Files.csv | Add-WaspAttachment -FormType Asset -WhatIf

        Previews a bulk upload from Path and AssociatedTag columns.
    .INPUTS
        Objects with Path and AssociatedTag properties.
    .OUTPUTS
        Wasp.Attachment. Describes each stored file, without its content.
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-uplodAttachmentsForForms
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-uplodBatchAttachmentsForForms
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Used in a script block.')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType('Wasp.Attachment')]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('FullName')]
        [string[]]$Path,

        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [Alias('AssetTag')]
        [string[]]$AssociatedTag,

        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateSet('Asset', 'AssetType', 'Employee', 'Customer', 'Contract', 'AssetFunding')]
        [string]$FormType,

        [ValidateSet('Unknown', 'Text', 'Image', 'Signature')]
        [string]$AttachmentType,

        [switch]$SetDefault,

        [ValidateRange(1, 500)]
        [int]$BatchSize = 10,

        [switch]$ThrowOnError,

        [switch]$Raw
    )

    begin {
        # WtFormId and UploadFileType values.
        $formIds = @{ Asset = 200; AssetType = 201; Employee = 112; Customer = 104; Contract = 117; AssetFunding = 203 }
        $typeIds = @{ Unknown = 0; Text = 1; Image = 2; Signature = 3 }
        $groups = New-Object System.Collections.Specialized.OrderedDictionary
    }

    process {
        $tags = @($AssociatedTag | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.Trim() })
        foreach ($item in $Path) {
            try {
                $file = Get-Item -LiteralPath (Resolve-WaspFilePath -Path $item) -ErrorAction Stop
                if ($file -isnot [System.IO.FileInfo]) { throw "'$item' is not a file." }
            }
            catch {
                Write-WaspInputError -ErrorRecord $_ -InputObject $item -ThrowOnError:$ThrowOnError
                continue
            }
            if (-not $PSCmdlet.ShouldProcess("$FormType $($tags -join ', ')", "Attach '$($file.Name)'")) { continue }
            $key = "$FormType|$($tags -join '|')"
            if (-not $groups.Contains($key)) {
                $groups[$key] = [pscustomobject]@{ Form = $formIds[$FormType]; Tags = $tags; Files = New-Object System.Collections.Generic.List[object] }
            }
            $groups[$key].Files.Add($file)
        }
    }

    end {
        if ($groups.Count -eq 0) { return }
        $context = Get-WaspContext
        $toModel = {
            param($Group)
            [ordered]@{
                AttachmentsList      = @(foreach ($file in $Group.Files) {
                        $type = if ($AttachmentType) { $AttachmentType } elseif ($file.Extension -match '\A\.(png|jpe?g|gif|bmp|tiff?|webp)\z') { 'Image' } else { 'Unknown' }
                        [ordered]@{
                            AttachmentFileByteArray = [System.IO.File]::ReadAllBytes($file.FullName)
                            AttachmentType          = $typeIds[$type]
                            AttachmentFileName      = $file.Name
                            IsDefaultAttachment     = [bool]$SetDefault
                        }
                    })
                AttachmentFormType   = $Group.Form
                AssociatedObjectList = @($Group.Tags)
            }
        }

        $list = @($groups.Values)
        if (@($list | Where-Object { $_.Files.Count -gt 500 }).Count -gt 0) {
            throw 'At most 500 files can be attached to the same records in one command.'
        }
        for ($start = 0; $start -lt $list.Count; $start += $BatchSize) {
            $chunk = @($list[$start..([math]::Min($start + $BatchSize, $list.Count) - 1)])
            $names = @($chunk | ForEach-Object { $_.Tags -join ', ' })
            if ($list.Count -eq 1) {
                $endpoint = 'public-api/attachments/uplodAttachmentsForForms'
                $body = & $toModel $chunk[0]
            }
            else {
                $endpoint = 'public-api/attachments/uplodBatchAttachmentsForForms'
                $body = @(foreach ($group in $chunk) { & $toModel $group })
            }
            $response = Invoke-WaspApi -Endpoint $endpoint -Method POST -Body $body -Context $context -ThrowOnError:$ThrowOnError
            if ($null -eq $response) {
                $unsent = $list.Count - $start - $chunk.Count
                if ($unsent -gt 0) { Write-Warning "$unsent more groups of files were not sent because of the error." }
                return
            }
            if ($Raw) { $response; continue }
            Expand-WaspResultList -Response $response -Operation "POST $endpoint" -Key $names -TypeName 'Wasp.Attachment' -ThrowOnError:$ThrowOnError |
                Select-Object -Property * -ExcludeProperty AttachmentData |
                ForEach-Object { Add-WaspTypeName -InputObject $_ -TypeName 'Wasp.Attachment' }
        }
    }
}
