function Get-WaspContext {
    [CmdletBinding()]
    param()

    $session = $script:WaspSession
    $settings = Read-WaspConfig

    if ($session) {
        $baseUri = Resolve-WaspBaseUri -BaseUrl $session.BaseUrl -AllowCustomHost:$session.AllowCustomHost
        $credential = [pscustomobject]@{ ApiKey = $session.ApiKey; Source = $session.Source }
    }
    else {
        $allowCustomHost = $false
        if (-not [string]::IsNullOrWhiteSpace($env:WASP_BASE_URL)) {
            $baseUrl = $env:WASP_BASE_URL
            if ($settings -and $settings.AllowCustomHost -and $settings.BaseUrl) {
                $trusted = Resolve-WaspBaseUri -BaseUrl $settings.BaseUrl -AllowCustomHost
                $candidate = Resolve-WaspBaseUri -BaseUrl $baseUrl -AllowCustomHost
                $allowCustomHost = $trusted.Authority -eq $candidate.Authority
            }
        }
        elseif ($settings -and -not [string]::IsNullOrWhiteSpace($settings.BaseUrl)) {
            $baseUrl = $settings.BaseUrl
            $allowCustomHost = $settings.AllowCustomHost -eq $true
        }
        else {
            throw 'AssetCloud is not configured. Run Connect-WaspAssetCloud for this session, or Set-WaspConfig -BaseUrl https://<tenant>.waspassetcloud.com to save it.'
        }
        $baseUri = Resolve-WaspBaseUri -BaseUrl $baseUrl -AllowCustomHost:$allowCustomHost
        $credential = Get-WaspApiKey -BaseUri $baseUri -Setting $settings
    }

    $context = [ordered]@{
        BaseUri   = $baseUri
        ApiKey    = $credential.ApiKey
        KeySource = $credential.Source
    }
    foreach ($name in $script:WaspTuningDefaults.Keys) {
        $value = $null
        if ($session -and $session.Tuning.Contains($name)) {
            $value = $session.Tuning[$name]
        }
        elseif ($settings) {
            $value = $settings.$name
        }
        $context[$name] = Resolve-WaspTuningValue -Name $name -Value $value
    }
    return [pscustomobject]$context
}
