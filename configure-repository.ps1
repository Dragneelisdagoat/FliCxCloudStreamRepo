param(
    [Parameter(Mandatory=$true)][string]$GitHubOwner,
    [string]$RepositoryName = "FliCxCloudStreamRepo",
    [string]$Branch = "main",
    [int]$PluginVersion = 0
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$base = "https://raw.githubusercontent.com/$GitHubOwner/$RepositoryName/$Branch"
$currentPluginListPath = Join-Path $root "plugins.json"
$existing = @()
if (Test-Path -LiteralPath $currentPluginListPath) {
    $existing = @(Get-Content -LiteralPath $currentPluginListPath -Raw | ConvertFrom-Json)
}

function Write-Utf8NoBom([string]$Path, [string]$Content) {
    [System.IO.File]::WriteAllText($Path, $Content, [System.Text.UTF8Encoding]::new($false))
}

$specs = @(
    [ordered]@{
        package = "FliCx.cs3"
        name = "Fli.cx"
        internalName = "FliCxProvider"
        description = "Browse and play available Fli.cx movie, TV, and anime sources in CloudStream."
        tvTypes = @("Movie", "TvSeries", "Anime")
        iconUrl = "https://fli.cx/favicon.ico"
    },
    [ordered]@{
        package = "CnoTo.cs3"
        name = "Cno.to"
        internalName = "CnoToProvider"
        description = "Search Cno.to movies and TV, browse episodes, play first-party HLS with listed-player fallbacks, and load subtitles."
        tvTypes = @("Movie", "TvSeries")
        iconUrl = "https://beta.cno.to/icons/apple-touch-icon.png"
    }
)

$plugins = @()
foreach ($spec in $specs) {
    $packagePath = Join-Path $root $spec.package
    if (-not (Test-Path -LiteralPath $packagePath)) {
        throw "Build package is missing: $packagePath"
    }

    $hash = (Get-FileHash -LiteralPath $packagePath -Algorithm SHA256).Hash.ToLowerInvariant()
    $size = (Get-Item -LiteralPath $packagePath).Length
    $current = $existing | Where-Object { $_.internalName -eq $spec.internalName } | Select-Object -First 1
    $version = if ($current) { [int]$current.version } else { 0 }
    $oldHash = if ($current) { ([string]$current.fileHash -replace '^sha256-', '').ToLowerInvariant() } else { '' }

    if ($spec.internalName -eq "FliCxProvider" -and $PluginVersion -gt 0) {
        $version = $PluginVersion
    } elseif ($oldHash -ne $hash) {
        $version = [Math]::Max(1, $version + 1)
    }

    $hashTag = $hash.Substring(0, 8)
    $packageStem = [System.IO.Path]::GetFileNameWithoutExtension($spec.package)
    Copy-Item -LiteralPath $packagePath -Destination (Join-Path $root "$packageStem-v$version-$hashTag.cs3") -Force
    $plugins += [ordered]@{
        url = "$base/$($spec.package)"
        status = 1
        version = $version
        apiVersion = 1
        name = $spec.name
        internalName = $spec.internalName
        authors = @("Exortal")
        description = $spec.description
        repositoryUrl = "https://github.com/$GitHubOwner/$RepositoryName"
        tvTypes = $spec.tvTypes
        language = "en"
        iconUrl = $spec.iconUrl
        fileSize = $size
        fileHash = "sha256-$hash"
    }
}

$repoManifest = [ordered]@{
    name = "Exortal"
    description = "CloudStream extensions by Exortal"
    manifestVersion = 1
    iconUrl = "$base/assets/exortal-logo.jpg"
    pluginLists = @("$base/plugins.json")
}
$repoJson = ($repoManifest | ConvertTo-Json -Depth 8) + "`n"
$pluginListJson = (ConvertTo-Json -InputObject $plugins -Depth 8) + "`n"
$snapshotHash = (Get-FileHash -LiteralPath (Join-Path $root "CnoTo.cs3") -Algorithm SHA256).Hash.ToLowerInvariant().Substring(0, 8)
$snapshotVersion = ($plugins | ForEach-Object { [int]$_.version } | Measure-Object -Maximum).Maximum

# Keep historical repository URLs live so existing CloudStream installs follow updates.
Get-ChildItem -LiteralPath $root -Filter "repo-v*-*.json" -File | ForEach-Object {
    Write-Utf8NoBom $_.FullName $repoJson
}
Get-ChildItem -LiteralPath $root -Filter "plugins-v*-*.json" -File | ForEach-Object {
    Write-Utf8NoBom $_.FullName $pluginListJson
}

Write-Utf8NoBom (Join-Path $root "repo.json") $repoJson
Write-Utf8NoBom (Join-Path $root "repo-v$snapshotVersion-$snapshotHash.json") $repoJson
Write-Utf8NoBom (Join-Path $root "plugins.json") $pluginListJson
Write-Utf8NoBom (Join-Path $root "plugins-v$snapshotVersion-$snapshotHash.json") $pluginListJson

Write-Host "Add this repository in CloudStream: $base/repo.json"
