# larp-Zer0-AMD - configure.ps1
#
# Stores the game folder once and writes game-dir.txt into the package
# folder. After that start.ps1 finds the game without further input.
#
# Call without an argument: asks for the path interactively.
# Call with an argument:  powershell -NoProfile -File bin\configure.ps1 -GameDir "D:\Games\..."
#
# Exit codes: 0 = stored, 1 = path unusable, 2 = nothing entered.

param(
    [string]$GameDir = ''
)

$ErrorActionPreference = 'Stop'

function Fail([string]$message, [int]$code = 1) {
    Write-Host ''
    Write-Host "ERROR: $message" -ForegroundColor Red
    Write-Host ''
    exit $code
}

$here = $PSScriptRoot
$pkg  = Split-Path -Parent $here

Write-Host 'larp-Zer0-AMD - Setup'
Write-Host ("Package folder: {0}" -f $pkg)
Write-Host ''

if (-not $GameDir) {
    Write-Host 'Enter the folder of the game, that is the folder that contains game_scarlett_master.exe.'
    Write-Host 'In Explorer, open that folder, copy the path from the address bar and paste it here.'
    Write-Host 'Press Enter without any input to cancel.'
    Write-Host ''
    $GameDir = Read-Host 'Game folder'
    if (-not $GameDir) { Fail 'no path entered. Nothing was changed.' 2 }
}

# Clean up quotation marks, whitespace and environment variables
$path = $GameDir.Trim().Trim('"').Trim("'").Trim()
if (-not $path) { Fail 'empty path. Nothing was changed.' 2 }

$path = [Environment]::ExpandEnvironmentVariables($path)
if ($path -eq '~') {
    $path = $env:USERPROFILE
} elseif ($path.StartsWith('~\') -or $path.StartsWith('~/')) {
    $path = Join-Path $env:USERPROFILE $path.Substring(2)
}

# If the exe itself was given, use the folder it lives in
if ($path -match '(?i)\.exe$') { $path = Split-Path -Parent $path }

if (-not $path) { Fail 'path does not point to a directory.' 2 }
if (-not (Test-Path -LiteralPath $path -PathType Container)) {
    Fail ("Folder not found:`n  {0}`nPlease check the drive letter and the spelling." -f $path)
}

$resolved = (Resolve-Path -LiteralPath $path).ProviderPath.TrimEnd('\')
$title = Join-Path $resolved 'game_scarlett_master.exe'

if (-not (Test-Path -LiteralPath $title -PathType Leaf)) {
    Write-Host ''
    Write-Host ("There is no game_scarlett_master.exe in this folder:`n  {0}" -f $resolved) -ForegroundColor Yellow

    # Look one level deeper and give hints instead of just rejecting the path
    $near = @()
    try {
        $near = @(Get-ChildItem -LiteralPath $resolved -Directory -ErrorAction SilentlyContinue |
            Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'game_scarlett_master.exe') } |
            Select-Object -First 5)
    } catch { }

    if ($near.Count -gt 0) {
        Write-Host ''
        Write-Host 'Found one level deeper - enter this path instead:' -ForegroundColor Yellow
        $near | ForEach-Object { Write-Host ("  {0}" -f $_.FullName) }
    } else {
        Write-Host ''
        Write-Host 'Exactly this file is expected, and it sits at the top level of the game folder.'
        Write-Host 'Example of a call with a path:'
        Write-Host '  configure.cmd -GameDir "D:\Games\GTA6"'
    }
    Fail 'game_scarlett_master.exe not found. Nothing was changed.' 1
}

# game-dir.txt: UTF-8 without BOM, one line, CRLF (start.ps1 trims both)
$target = Join-Path $pkg 'game-dir.txt'
$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($target, $resolved + [Environment]::NewLine, $utf8)

# Read back and prove that the path arrived
$check = ''
if (Test-Path -LiteralPath $target) {
    $check = (Get-Content -LiteralPath $target -TotalCount 1)
    if ($check) { $check = $check.Trim().TrimStart([char]0xFEFF) }
}
if ($check -ne $resolved) {
    Fail ("game-dir.txt could not be written:`n  {0}`nIs the package folder on a read-only drive?" -f $target)
}

Write-Host ''
Write-Host 'Stored.' -ForegroundColor Green
Write-Host ("  Game folder:  {0}" -f $resolved)
Write-Host ("  Title:        {0}" -f $title)
Write-Host ("  File:         {0}" -f $target)
Write-Host ''
Write-Host 'Next step: double-click start.cmd.'
Write-Host 'In game, F10 shows the video settings (upscaler, frame generation, frame rate).'
exit 0
