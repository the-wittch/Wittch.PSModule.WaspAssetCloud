function Save-WaspAttachment {
    <#
    .SYNOPSIS
        Downloads attachments to files.
    .DESCRIPTION
        Calls POST public-api/attachments/download/{guid} and streams each file straight to disk. File
        names from the service are reduced to a plain name, so they cannot write outside the
        destination folder.
    .PARAMETER AttachmentGuid
        Identifier of the attachment, from Get-WaspAttachment.
    .PARAMETER AttachmentFileName
        File name to use. Defaults to the identifier.
    .PARAMETER Destination
        Existing folder to save to. Defaults to the current folder.
    .PARAMETER Force
        Replace existing files.
    .PARAMETER TimeoutSec
        Seconds to wait for each file. Default 600.
    .PARAMETER ThrowOnError
        Stop with a terminating error instead of writing a non-terminating error.
    .EXAMPLE
        Get-WaspAttachment -AssociatedTag 'LAPTOP-001' -FormName Asset | Save-WaspAttachment -Destination .\Files

        Downloads all files of one asset.
    .INPUTS
        Objects with AttachmentGuid and AttachmentFileName properties.
    .OUTPUTS
        System.IO.FileInfo
    .LINK
        https://www.waspassetcloud.com/Help/Details?apiId=POST-public-api-attachments-download-guid
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([System.IO.FileInfo])]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [Alias('Guid')]
        [guid]$AttachmentGuid,

        [Parameter(ValueFromPipelineByPropertyName)]
        [Alias('FileName')]
        [string]$AttachmentFileName,

        [ValidateNotNullOrEmpty()]
        [string]$Destination = '.',

        [switch]$Force,

        [ValidateRange(1, 86400)]
        [int]$TimeoutSec = 600,

        [switch]$ThrowOnError
    )

    begin {
        $context = $null
        $folder = Resolve-WaspFilePath -Path $Destination
        if (-not (Test-Path -LiteralPath $folder -PathType Container)) {
            throw "The folder '$folder' does not exist."
        }
        $invalid = '[\x00-\x1F<>:"/\\|?*]'
    }

    process {
        $name = ([string]$AttachmentFileName).Split([char[]]'/\')[-1] -replace $invalid, '_'
        $name = $name.Trim().TrimEnd('.')
        if ($name.Length -eq 0 -or $name -match '\A\.+\z') { $name = $AttachmentGuid.ToString('D') }
        if ($name -match '\A(con|prn|aux|nul|com\d|lpt\d)(\.|\z)') { $name = "_$name" }
        $path = Join-Path $folder $name

        if ($PSCmdlet.ShouldProcess($path, 'Download attachment')) {
            if (-not $context) { $context = Get-WaspContext }
            try {
                Save-WaspStream -Endpoint "public-api/attachments/download/$($AttachmentGuid.ToString('D'))" -Path $path -Force:$Force -TimeoutSec $TimeoutSec -Context $context -ThrowOnError:$ThrowOnError
            }
            catch {
                if ($ThrowOnError) { throw }
                Write-Error -ErrorRecord $_
            }
        }
    }
}
