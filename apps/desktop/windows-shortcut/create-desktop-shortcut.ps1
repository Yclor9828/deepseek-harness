# Create a Windows Desktop shortcut that launches the prepared DeepSeek Harness
# Electron desktop app directly (skipping repeated dev preflight checks) with the
# custom high-DPI icon.

param(
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path,
    [string]$ShortcutName = 'DeepSeek Harness',
    [string]$DshHome = (Join-Path $env:USERPROFILE '.dsh'),
    [switch]$OpenDevTools
)

$ErrorActionPreference = 'Stop'

$desktopDir = Join-Path $RepoRoot 'apps\desktop'
$electronExe = Join-Path $desktopDir 'node_modules\electron\dist\electron.exe'
$userDataDir = Join-Path $desktopDir '.desktop-dev\electron-user-data'
$primaryRuntimeDir = Join-Path $desktopDir '.desktop-build\targets\win-x64\runtime\primary-runtime'
$runtimeManifest = Join-Path $desktopDir '.desktop-build\development\project\desktop-runtime.json'

if (-not (Test-Path $electronExe)) {
    throw "Electron binary not found at '$electronExe'. Run 'pnpm --filter @deepseek-ai/dsh-desktop exec install-electron' first."
}
if (-not (Test-Path $primaryRuntimeDir) -or -not (Test-Path $runtimeManifest)) {
    throw "Desktop development runtime is not prepared yet. Run 'pnpm run start:desktop' once from '$RepoRoot' first."
}

$iconStorageDir = Join-Path $env:LOCALAPPDATA 'DeepSeekHarness'
New-Item -ItemType Directory -Path $iconStorageDir -Force | Out-Null
$icoDest = Join-Path $iconStorageDir 'dsh-custom.ico'
Copy-Item -Force (Join-Path $PSScriptRoot 'dsh-custom.ico') $icoDest

$devToolsFlag = if ($OpenDevTools) { '1' } else { '0' }
$launchCmd = "`$env:DSH_HOME='$DshHome'; `$env:DSH_DESKTOP_PRIMARY_RUNTIME_DIR='$primaryRuntimeDir'; `$env:DSH_DESKTOP_OPEN_DEVTOOLS='$devToolsFlag'; Start-Process -FilePath '$electronExe' -WorkingDirectory '$desktopDir' -ArgumentList '--user-data-dir=$userDataDir','$desktopDir'"

$desktopPath = [Environment]::GetFolderPath('Desktop')
$lnkPath = Join-Path $desktopPath "$ShortcutName.lnk"

$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($lnkPath)
$shortcut.TargetPath = 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'
$shortcut.Arguments = "-NoProfile -WindowStyle Hidden -Command `"$launchCmd`""
$shortcut.WorkingDirectory = $desktopDir
$shortcut.IconLocation = "$icoDest,0"
$shortcut.Description = 'Launch DeepSeek Harness Desktop'
$shortcut.WindowStyle = 7
$shortcut.Save()

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class DshShellNotify {
    [DllImport("shell32.dll")]
    public static extern void SHChangeNotify(int wEventId, uint uFlags, IntPtr dwItem1, IntPtr dwItem2);
}
"@
[DshShellNotify]::SHChangeNotify(0x08000000, 0x0000, [IntPtr]::Zero, [IntPtr]::Zero)

Write-Host "Created shortcut: $lnkPath"
Write-Host "Icon: $icoDest"
