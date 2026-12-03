param(
    [Parameter(Mandatory=$true)][string]$GitHubOwner,
    [string]$RepositoryName = "FliCxCloudStreamRepo",
    [string]$Branch = "main",
    [int]$PluginVersion = 6
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$base = "https://raw.githubusercontent.com/$GitHubOwner/$RepositoryName/$Branch"
$pluginPath = Join-Path $root "FliCx.cs3"
$pluginHash = (Get-FileHash -LiteralPath $pluginPath -Algorithm SHA256).Hash.ToLowerInvariant()
$pluginSize = (Get-Item -LiteralPath $pluginPath).Length
$hashTag = $pluginHash.Substring(0, 8)
$pluginFileName = "FliCx-v$PluginVersion-$hashTag.cs3"
$pluginListFileName = "plugins-v$PluginVersion-$hashTag.json"
$repoFileName = "repo-v$PluginVersion-$hashTag.json"
Copy-Item -LiteralPath $pluginPath -Destination (Join-Path $root $pluginFileName) -Force
$repoManifest = [ordered]@{
    name = "Fli.cx CloudStream"
    description = "Fli.cx movie, TV, anime, subtitle, and available-quality extension"
    manifestVersion = 1
    iconUrl = "https://fli.cx/favicon.ico"
    pluginLists = @("$base/$pluginListFileName")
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
$repoJson = $repoManifest | ConvertTo-Json -Depth 8
$pluginListJson = ConvertTo-Json -InputObject @($plugin) -Depth 8
$repoJson | Set-Content -LiteralPath (Join-Path $root "repo.json") -Encoding UTF8
$repoJson | Set-Content -LiteralPath (Join-Path $root $repoFileName) -Encoding UTF8
$pluginListJson | Set-Content -LiteralPath (Join-Path $root "plugins.json") -Encoding UTF8
$pluginListJson | Set-Content -LiteralPath (Join-Path $root $pluginListFileName) -Encoding UTF8
Write-Host "Add this repository in CloudStream: $base/$repoFileName"
