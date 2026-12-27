function Test-WaspWindowsPlatform {
    # 5.1 has no $IsWindows.
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return [System.Environment]::OSVersion.Platform -eq [System.PlatformID]::Win32NT
}
