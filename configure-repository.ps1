param(
    [Parameter(Mandatory=$true)][string]$GitHubOwner,
    [string]$RepositoryName = "FliCxCloudStreamRepo",
    [string]$Branch = "main",
    [int]$PluginVersion = 5
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$base = "https://raw.githubusercontent.com/$GitHubOwner/$RepositoryName/$Branch"
$pluginPath = Join-Path $root "FliCx.cs3"
$pluginHash = (Get-FileHash -LiteralPath $pluginPath -Algorithm SHA256).Hash.ToLowerInvariant()
$pluginSize = (Get-Item -LiteralPath $pluginPath).Length
$pluginFileName = "FliCx-v$PluginVersion-$($pluginHash.Substring(0, 8)).cs3"
Copy-Item -LiteralPath $pluginPath -Destination (Join-Path $root $pluginFileName) -Force
$repoManifest = [ordered]@{
    name = "Fli.cx CloudStream"
    description = "Fli.cx movie, TV, anime, subtitle, and available-quality extension"
    manifestVersion = 1
    iconUrl = "https://fli.cx/favicon.ico"
    pluginLists = @("$base/plugins.json")
}
$plugin = [ordered]@{
    url = "$base/$pluginFileName"
    status = 1
    version = $PluginVersion
    apiVersion = 1
    name = "Fli.cx"
    internalName = "FliCxProvider"
    authors = @("Codex")
    description = "Browse and play available Fli.cx movie, TV, and anime sources in CloudStream."
    repositoryUrl = "https://github.com/$GitHubOwner/$RepositoryName"
    tvTypes = @("Movie", "TvSeries", "Anime")
    language = "en"
    iconUrl = "https://fli.cx/favicon.ico"
    fileSize = $pluginSize
    fileHash = "sha256-$pluginHash"
}
$repoManifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $root "repo.json") -Encoding UTF8
(ConvertTo-Json -InputObject @($plugin) -Depth 8) | Set-Content -LiteralPath (Join-Path $root "plugins.json") -Encoding UTF8
Write-Host "Add this repository in CloudStream: $base/repo.json"
