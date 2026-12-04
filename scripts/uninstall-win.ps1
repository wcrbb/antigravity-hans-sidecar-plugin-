param(
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'Antigravity-Hans'),
    [switch]$RemoveBinary
)

$ErrorActionPreference = 'Stop'

$pluginRoot = Join-Path $env:USERPROFILE '.gemini\config\plugins\antigravity-hans-plugin'
if (Test-Path $pluginRoot) {
    Remove-Item -Recurse -Force $pluginRoot
    Write-Host "[antigravity-hans-sidecar] Removed native sidecar plugin: $pluginRoot" -ForegroundColor Yellow
}

Get-Process -Name 'antigravity-hans' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Write-Host "[antigravity-hans-sidecar] Stopped running antigravity-hans process (if any)."

if ($RemoveBinary -and (Test-Path $InstallDir)) {
    Remove-Item -Recurse -Force $InstallDir
    Write-Host "[antigravity-hans-sidecar] Removed binary directory: $InstallDir" -ForegroundColor Yellow
}

Write-Host "[antigravity-hans-sidecar] Uninstall complete." -ForegroundColor Green
