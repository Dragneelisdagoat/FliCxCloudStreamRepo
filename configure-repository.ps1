param(
    [Parameter(Mandatory=$true)][string]$GitHubOwner,
    [string]$RepositoryName = "FliCxCloudStreamRepo",
    [string]$Branch = "main",
    [int]$PluginVersion = 0
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$base = "https://raw.githubusercontent.com/$GitHubOwner/$RepositoryName/$Branch"
$pluginPath = Join-Path $root "FliCx.cs3"
$currentPluginListPath = Join-Path $root "plugins.json"

if ($PluginVersion -le 0) {
    if (Test-Path -LiteralPath $currentPluginListPath) {
        $currentPlugin = @(Get-Content -LiteralPath $currentPluginListPath -Raw | ConvertFrom-Json) | Select-Object -First 1
        $PluginVersion = [int]$currentPlugin.version + 1
    } else {
        $PluginVersion = 1
    }
}

$pluginHash = (Get-FileHash -LiteralPath $pluginPath -Algorithm SHA256).Hash.ToLowerInvariant()
$pluginSize = (Get-Item -LiteralPath $pluginPath).Length
$hashTag = $pluginHash.Substring(0, 8)
$pluginFileName = "FliCx-v$PluginVersion-$hashTag.cs3"
$pluginListFileName = "plugins-v$PluginVersion-$hashTag.json"
$repoFileName = "repo-v$PluginVersion-$hashTag.json"
$logoUrl = "$base/assets/exortal-logo.jpg"

function Write-Utf8NoBom([string]$Path, [string]$Content) {
    [System.IO.File]::WriteAllText($Path, $Content, [System.Text.UTF8Encoding]::new($false))
}

Copy-Item -LiteralPath $pluginPath -Destination (Join-Path $root $pluginFileName) -Force

$repoManifest = [ordered]@{
    name = "Exortal"
    description = "CloudStream extensions by Exortal"
    manifestVersion = 1
    iconUrl = $logoUrl
    pluginLists = @("$base/plugins.json")
}
$plugin = [ordered]@{
    url = "$base/FliCx.cs3"
    status = 1
    version = $PluginVersion
    apiVersion = 1
    name = "Fli.cx"
    internalName = "FliCxProvider"
    authors = @("Exortal")
    description = "Browse and play available Fli.cx movie, TV, and anime sources in CloudStream."
    repositoryUrl = "https://github.com/$GitHubOwner/$RepositoryName"
    tvTypes = @("Movie", "TvSeries", "Anime")
    language = "en"
    iconUrl = "https://fli.cx/favicon.ico"
    fileSize = $pluginSize
    fileHash = "sha256-$pluginHash"
}

$repoJson = ($repoManifest | ConvertTo-Json -Depth 8) + "`n"
$pluginListJson = (ConvertTo-Json -InputObject @($plugin) -Depth 8) + "`n"

# Keep every old repository URL pointed at the live list, so existing installs update in place.
Get-ChildItem -LiteralPath $root -Filter "repo-v*-*.json" -File | ForEach-Object {
    Write-Utf8NoBom $_.FullName $repoJson
}
Get-ChildItem -LiteralPath $root -Filter "plugins-v*-*.json" -File | ForEach-Object {
    Write-Utf8NoBom $_.FullName $pluginListJson
}

Write-Utf8NoBom (Join-Path $root "repo.json") $repoJson
Write-Utf8NoBom (Join-Path $root $repoFileName) $repoJson
Write-Utf8NoBom (Join-Path $root "plugins.json") $pluginListJson
Write-Utf8NoBom (Join-Path $root $pluginListFileName) $pluginListJson

Write-Host "Add this repository in CloudStream: $base/repo.json"
