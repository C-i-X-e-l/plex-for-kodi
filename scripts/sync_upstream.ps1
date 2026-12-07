<#
.SYNOPSIS
    Sync feat/modern-vertical-ui with upstream pannal/plex-for-kodi (develop_kodi21).
.EXAMPLE
    .\scripts\sync_upstream.ps1
    .\scripts\sync_upstream.ps1 -Publish -Deploy
#>
param(
    [string]$UpstreamRemote = "upstream",
    [string]$UpstreamBranch = "develop_kodi21",
    [string]$TargetBranch = "feat/modern-vertical-ui",
    [switch]$Publish,
    [switch]$Deploy
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Python = Join-Path $RepoRoot ".venv\Scripts\python.exe"
if (-not (Test-Path $Python)) { $Python = "python" }

Set-Location $RepoRoot

$status = git status --porcelain
if ($status) {
    Write-Error "Working tree is dirty. Commit or stash changes before syncing upstream."
    exit 1
}

$branch = (git rev-parse --abbrev-ref HEAD).Trim()
if ($branch -ne $TargetBranch) {
    Write-Host "Switching to $TargetBranch..."
    git checkout $TargetBranch
}

Write-Host "Fetching $UpstreamRemote/$UpstreamBranch..."
git fetch $UpstreamRemote $UpstreamBranch

$count = [int](git rev-list --count "HEAD..$UpstreamRemote/$UpstreamBranch").Trim()
if ($count -eq 0) {
    Write-Host "Already up to date with $UpstreamRemote/$UpstreamBranch."
    exit 0
}

Write-Host "`nIncoming commits ($count):"
git log --oneline -n 25 "HEAD..$UpstreamRemote/$UpstreamBranch"

Write-Host "`nMerging $UpstreamRemote/$UpstreamBranch into $TargetBranch..."
git merge --no-edit "$UpstreamRemote/$UpstreamBranch"
if ($LASTEXITCODE -ne 0) {
    Write-Warning "Merge conflicts detected! Resolve the conflicted files, run 'git commit', then re-run tests & deploy."
    git diff --name-only --diff-filter=U
    exit 1
}

# Ensure addon.xml retains a +modern.N version suffix
$addonPath = Join-Path $RepoRoot "addon.xml"
$addonXml = Get-Content -Raw -Encoding UTF8 $addonPath
if ($addonXml -match '(?s)(<addon\b[^>]*\bversion=")([^"]+)(")') {
    $ver = $Matches[2]
    if ($ver -notlike "*+modern.*") {
        $newVer = "$ver+modern.1"
        $addonXml = [regex]::Replace($addonXml, '(?s)(<addon\b[^>]*\bversion=")[^"]+(")', ('$1' + $newVer + '$2'), 1)
        [System.IO.File]::WriteAllText($addonPath, $addonXml, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "Updated addon.xml version from $ver to $newVer"
        git add addon.xml
        git commit --amend --no-edit
    }
}

Write-Host "`nRunning core test suites..."
& $Python -m pytest -q tests/test_modern_ui.py tests/test_templates.py tests/test_i18n.py tests/test_home_hubs.py tests/test_osd.py tests/test_seekdialog_markers.py tests/test_settings_util.py
if ($LASTEXITCODE -ne 0) {
    Write-Error "Tests failed after upstream merge!"
    exit $LASTEXITCODE
}

Write-Host "`nBuilding Kodi zips & repo..."
$repoArgs = @((Join-Path $RepoRoot "scripts\build_kodi_repo.py"))
if ($Publish) { $repoArgs += "--publish" }
& $Python @repoArgs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if ($Deploy) {
    Write-Host "`nDeploying to configured local TVs..."
    & $Python (Join-Path $RepoRoot "scripts\deploy_tvs.py")
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Host "`nSync complete! Review git log and push with: git push origin $TargetBranch"
