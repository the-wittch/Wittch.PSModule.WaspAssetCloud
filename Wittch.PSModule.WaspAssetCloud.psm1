<#
    .SYNOPSIS
        WASP AssetCloud PowerShell module loader.
    .NOTES
        Author: Wittch
#>

$script:WaspModuleRoot = $PSScriptRoot
$script:WaspModuleName = 'Wittch.PSModule.WaspAssetCloud'

$script:WaspSession = $null
$script:WaspHttpClient = $null
$script:WaspModelSchema = $null

$script:WaspSettingNames = @(
    'BaseUrl', 'AllowCustomHost', 'SecretVault', 'SecretName', 'SecretTenant',
    'TimeoutSec', 'MaximumRetryCount', 'RetryDelaySec', 'PageSize', 'BatchSize'
)
$script:WaspTuningDefaults = [ordered]@{
    TimeoutSec        = @{ Default = 60; Minimum = 1; Maximum = 600 }
    MaximumRetryCount = @{ Default = 3; Minimum = 0; Maximum = 10 }
    RetryDelaySec     = @{ Default = 2; Minimum = 1; Maximum = 60 }
    PageSize          = @{ Default = 100; Minimum = 1; Maximum = 500 }
    BatchSize         = @{ Default = 500; Minimum = 1; Maximum = 500 }
}
$script:WaspMaximumRetryDelaySec = 60
$script:WaspMaximumRequestDurationSec = 300
$script:WaspMaximumJsonDepth = 20
$script:WaspFilterOperators = @('eq', 'neq', 'lt', 'lte', 'gt', 'gte', 'startswith', 'endswith', 'contains', 'doesnotcontain')

# Dot-sourcing inside a function would drop the functions when it returns.
foreach ($folder in @('Private', 'Public')) {
    $scriptFiles = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot $folder) -Filter '*.ps1' -File -Recurse -ErrorAction Stop | Sort-Object -Property FullName)
    foreach ($scriptFile in $scriptFiles) {
        try {
            . $scriptFile.FullName
        }
        catch {
            throw "Failed to load module script '$($scriptFile.Name)': $($_.Exception.Message)"
        }
    }
}
Remove-Variable -Name folder, scriptFiles, scriptFile -ErrorAction SilentlyContinue

Export-ModuleMember -Function @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'Public') -Filter '*.ps1' -File -Recurse | ForEach-Object { $_.BaseName })

$ExecutionContext.SessionState.Module.OnRemove = {
    if ($script:WaspHttpClient) { $script:WaspHttpClient.Dispose() }
    $script:WaspSession = $null
}
