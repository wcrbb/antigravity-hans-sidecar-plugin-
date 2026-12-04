param(
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'Antigravity-Hans'),
    [switch]$SkipShortcutPatch
)

$ErrorActionPreference = 'Stop'

Write-Host "[antigravity-hans-sidecar] Querying latest release of yuexps/Antigravity-Hans..." -ForegroundColor Cyan
$rel = Invoke-RestMethod -Uri 'https://api.github.com/repos/yuexps/Antigravity-Hans/releases/latest' -Headers @{ 'User-Agent' = 'Antigravity-Hans-Sidecar-Installer' }
$tag = $rel.tag_name
$exeAsset = $rel.assets | Where-Object { $_.name -eq 'antigravity-hans-windows-amd64.exe' } | Select-Object -First 1
$sumAsset = $rel.assets | Where-Object { $_.name -eq 'SHA256SUMS' } | Select-Object -First 1

if (-not $exeAsset -or -not $sumAsset) {
    throw "Could not find Windows binary or SHA256SUMS in release $tag."
}

New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
$exePath = Join-Path $InstallDir 'antigravity-hans.exe'
$tmpExe = Join-Path $InstallDir 'antigravity-hans.exe.tmp'
$sumPath = Join-Path $InstallDir 'SHA256SUMS'

Write-Host "[antigravity-hans-sidecar] Downloading $tag..."
Invoke-WebRequest -Uri $exeAsset.browser_download_url -OutFile $tmpExe -UseBasicParsing
Invoke-WebRequest -Uri $sumAsset.browser_download_url -OutFile $sumPath -UseBasicParsing

$actual = (Get-FileHash -Path $tmpExe -Algorithm SHA256).Hash.ToLower()
$expectedLine = (Get-Content $sumPath | Select-String 'antigravity-hans-windows-amd64.exe').Line
$expected = ($expectedLine -split '\s+')[0].ToLower()
if ($actual -ne $expected) {
    Remove-Item $tmpExe -Force -ErrorAction SilentlyContinue
    throw "SHA256 mismatch! Expected $expected, got $actual."
}
Write-Host "[antigravity-hans-sidecar] SHA256 verified ($actual)." -ForegroundColor Green

# Stop existing process if updating in-place
Get-Process -Name 'antigravity-hans' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 300
Move-Item -LiteralPath $tmpExe -Destination $exePath -Force

# Remove legacy standalone Windows Startup service if present
try { & $exePath --service uninstall | Out-Null } catch {}

# Register Native Antigravity Plugin Sidecar
$pluginRoot = Join-Path $env:USERPROFILE '.gemini\config\plugins\antigravity-hans-plugin'
$sidecarDir = Join-Path $pluginRoot 'sidecars\hans-engine'
New-Item -ItemType Directory -Path $sidecarDir -Force | Out-Null

$pluginJson = @{
    name        = 'antigravity-hans-plugin'
    description = 'Native Antigravity Sidecar wrapper for yuexps/Antigravity-Hans (zero-patch Chinese localization).'
} | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText((Join-Path $pluginRoot 'plugin.json'), $pluginJson, [System.Text.UTF8Encoding]::new($false))

$sidecarJson = @{
    command        = $exePath
    args           = @('--daemon', '--no-tray', '--attach-only', '--app')
    restart_policy = 'always'
    display_name   = 'Antigravity 汉化引擎'
    description    = 'Zero-patch CDP Chinese localization daemon managed natively by Antigravity.'
    has_web_ui     = $false
} | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText((Join-Path $sidecarDir 'sidecar.json'), $sidecarJson, [System.Text.UTF8Encoding]::new($false))
Write-Host "[antigravity-hans-sidecar] Registered native sidecar at $sidecarDir\sidecar.json" -ForegroundColor Green

if (-not $SkipShortcutPatch) {
    $wsh = New-Object -ComObject WScript.Shell
    $shortcuts = @(
        (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Antigravity.lnk'),
        (Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar\Antigravity.lnk'),
        (Join-Path $env:USERPROFILE 'Desktop\Antigravity.lnk')
    )
    foreach ($lnk in $shortcuts) {
        if (Test-Path $lnk) {
            try {
                $sc = $wsh.CreateShortcut($lnk)
                if ($sc.Arguments -notmatch 'remote-debugging-port') {
                    $sc.Arguments = ('--remote-debugging-port=0 ' + $sc.Arguments).Trim()
                    $sc.Save()
                    Write-Host "[antigravity-hans-sidecar] Enabled --remote-debugging-port=0 on $lnk"
                }
            } catch {}
        }
    }
}

Write-Host "[antigravity-hans-sidecar] Done! Antigravity will automatically manage the localization sidecar." -ForegroundColor Cyan
