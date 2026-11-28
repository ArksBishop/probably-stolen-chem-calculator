# Build a release zip: dist/ProbablyStolen-ChemCalculator-v<version>.zip
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File .\build-release.ps1 -Version 1.2
# Keep this file ASCII-only: Windows PowerShell 5.1 reads .ps1 as ANSI and breaks on non-ASCII.

param([string]$Version = "1.2")

$ErrorActionPreference = "Stop"
$root  = $PSScriptRoot
$dist  = Join-Path $root "dist"
$stage = Join-Path $dist "_stage"
$name  = "ProbablyStolen-ChemCalculator"

# Prefer index.html (the file GitHub Pages serves), otherwise take the first html
$src = Join-Path $root "index.html"
if (-not (Test-Path $src)) {
    $f = Get-ChildItem -Path $root -Filter *.html -File | Select-Object -First 1
    if (-not $f) { throw "No .html file found in $root" }
    $src = $f.FullName
}

if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Path $stage | Out-Null

Copy-Item $src (Join-Path $stage "index.html")
foreach ($f in @("README.md", "LICENSE")) {
    $p = Join-Path $root $f
    if (Test-Path $p) { Copy-Item $p $stage }
}

$zip = Join-Path $dist ("{0}-v{1}.zip" -f $name, $Version)
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $zip
Remove-Item $stage -Recurse -Force

Write-Host ("Built: " + $zip) -ForegroundColor Green
Write-Host ("Size : " + [math]::Round((Get-Item $zip).Length / 1KB, 1) + " KB")
Write-Host "Next : create a GitHub Release, upload this zip, tag it v$Version"
