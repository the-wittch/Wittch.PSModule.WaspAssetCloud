function Save-WaspStream {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Endpoint,
        [AllowNull()][object]$Body,
        [Parameter(Mandatory)][string]$Path,
        [switch]$Force,
        [int]$TimeoutSec = 600,
        [object]$Context,
        [switch]$ThrowOnError
    )

    if ((Test-Path -LiteralPath $Path) -and -not $Force) {
        throw "The file '$Path' already exists. Use -Force to replace it."
    }
    $directory = Split-Path -Path $Path -Parent
    if (-not (Test-Path -LiteralPath $directory -PathType Container)) {
        throw "The folder '$directory' does not exist."
    }

    $temporary = Join-Path $directory ('.{0}.partial' -f [guid]::NewGuid().ToString('N'))
    try {
        $response = Invoke-WaspApi -Endpoint $Endpoint -Method POST -Body $Body -ReadOnly -Context $Context -TimeoutSec $TimeoutSec -OutFile $temporary -ThrowOnError:$ThrowOnError
        if ($null -eq $response -or $response.HasError -eq $true) { return }
        Move-Item -LiteralPath $temporary -Destination $Path -Force -ErrorAction Stop -WhatIf:$false -Confirm:$false
        Get-Item -LiteralPath $Path -Force
    }
    finally {
        if (Test-Path -LiteralPath $temporary) {
            Remove-Item -LiteralPath $temporary -Force -WhatIf:$false -Confirm:$false
        }
    }
}
