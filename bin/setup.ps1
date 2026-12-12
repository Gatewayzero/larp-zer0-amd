# larp-Zer0-AMD - setup.ps1
#
# One-time setup for newcomers. Checks the machine, checks the package, stores
# the game folder, runs the preflight and, on request, creates a desktop
# shortcut. Changes nothing outside the package folder
# (exception: the desktop shortcut, only with -Shortcut).
#
# Usage:
#   setup.cmd                        asks for the game folder (dialog)
#   setup.cmd -GameDir "D:\Games"    no prompt
#   setup.cmd -Shortcut              also creates a desktop shortcut
#
# Exit codes (same as bin\configure.ps1):
#   0 = everything set up and verified
#   1 = a requirement is missing (Windows version, 64-bit, package files, preflight)
#   2 = no game folder given / cancelled

param(
    [string]$GameDir = '',
    [switch]$Shortcut,
    [switch]$NoPrompt
)

$ErrorActionPreference = 'Stop'

$here = $PSScriptRoot
if (Test-Path -LiteralPath (Join-Path $here 'bin\larp.exe')) { $pkg = $here }
else { $pkg = Split-Path -Parent $here }
$bin  = Join-Path $pkg 'bin'
$larp = Join-Path $bin 'larp.exe'

function Line { param([string]$t = '') Write-Host $t }
function Ok   { param([string]$t) Write-Host ("  [ok]      " + $t) -ForegroundColor Green }
function No   { param([string]$t) Write-Host ("  [missing] " + $t) -ForegroundColor Red }
function Info { param([string]$t) Write-Host ("            " + $t) -ForegroundColor DarkGray }
function Head { param([string]$t) Line; Write-Host $t -ForegroundColor Cyan }

function Fail([string]$message, [string]$hint = '', [int]$code = 1) {
    Line
    Write-Host ("ERROR: " + $message) -ForegroundColor Red
    if ($hint) { Line $hint }
    Line
    Write-Host 'Nothing was started. Fix the problem above, then run setup.cmd again.'
    Line
    exit $code
}

Line
Write-Host '==============================================' -ForegroundColor Cyan
Write-Host ' larp-Zer0-AMD - Setup for newcomers' -ForegroundColor Cyan
Write-Host '==============================================' -ForegroundColor Cyan
Info ("Package folder: " + $pkg)

# ---------------------------------------------------------------- 1. Machine
Head '1/5  Windows and processor'

$os = [Environment]::OSVersion.Version
$build = $os.Build
if ([Environment]::Is64BitOperatingSystem) { Ok 'Windows 64-bit' } else { No 'Windows 32-bit' }
Ok ("Windows " + $os.Major + "." + $os.Minor + " (build " + $build + ")")

if (-not [Environment]::Is64BitOperatingSystem) {
    Fail 'This package needs 64-bit Windows. The layer does not run on 32-bit Windows.' `
        'Windows 10/11 x64 is the requirement; 32-bit cannot be added later.' 1
}
if ($build -lt 10240) {
    Fail ("Windows build " + $build + " is too old.") 'Windows 10 (build 10240) or Windows 11 is required.' 1
}
if ($build -lt 22000) {
    Info 'Windows 10 detected. The layer runs there, but it is measured on Windows 11.'
} else {
    Info 'Windows 11 detected.'
}
if (-not [Environment]::Is64BitProcess) {
    Info 'Note: this PowerShell runs as a 32-bit process; the x64 DLLs still load correctly.'
}
if ($env:PROCESSOR_ARCHITECTURE -and $env:PROCESSOR_ARCHITECTURE -notmatch 'AMD64|ARM64') {
    Info ("Processor architecture: " + $env:PROCESSOR_ARCHITECTURE)
}

# ---------------------------------------------------------------- 2. Package files
Head '2/5  Package files'

$needFile = @(
    @{ Path = 'bin\larp.exe';                        Required = $true;  What = 'the layer, 14.4 MB' },
    @{ Path = 'bin\configure.ps1';                   Required = $true;  What = 'game folder setup' },
    @{ Path = 'start.ps1';                           Required = $true;  What = 'launcher' },
    @{ Path = 'config\options.ini';                  Required = $true;  What = 'frame rate, stream budget' },
    @{ Path = 'config\settings.ini';                 Required = $true;  What = 'default settings' },
    @{ Path = 'config\user.env';                     Required = $true;  What = 'layer switches' }
)
$needDir = @(
    @{ Path = 'bin\D3D12';           What = 'DirectX 12 runtime, Agility SDK' },
    @{ Path = 'bin\fsr';             What = 'AMD FidelityFX (FSR, Frame Generation)' },
    @{ Path = 'bin\xess';            What = 'Intel XeSS (Frame Generation)' },
    @{ Path = 'bin\shader-replace';  What = '158 replacement shaders' }
)

$missing = @()
foreach ($n in $needFile) {
    $p = Join-Path $pkg $n.Path
    if (Test-Path -LiteralPath $p -PathType Leaf) { Ok ($n.Path + '  (' + $n.What + ')') }
    else { No ($n.Path + '  (' + $n.What + ')'); $missing += $n.Path }
}
foreach ($n in $needDir) {
    $p = Join-Path $pkg $n.Path
    if (Test-Path -LiteralPath $p -PathType Container) {
        $count = @(Get-ChildItem -LiteralPath $p -File -ErrorAction SilentlyContinue).Count
        Ok ($n.Path + '\  (files: ' + $count + ', ' + $n.What + ')')
        if ($n.Path -eq 'bin\shader-replace' -and $count -lt 100) {
            Info 'There are far fewer replacement shaders than expected (should be 158).'
        }
    } else { No ($n.Path + '\  (' + $n.What + ')'); $missing += ($n.Path + '\') }
}

# Is this the source archive from the repository page instead of a release ZIP?
# Only checked when the layer binary is absent: a release ZIP that merely lost
# one file or one folder still keeps the other binaries and is not flagged.
$isSourceArchive = $false
if (-not (Test-Path -LiteralPath $larp -PathType Leaf)) {
    $srcMarker = @('.gitattributes', '.gitignore', 'Cargo.toml', 'Cargo.lock', '.github')
    $markerHits = @($srcMarker | Where-Object { Test-Path -LiteralPath (Join-Path $pkg $_) })
    $mdCount = @(Get-ChildItem -LiteralPath $pkg -Filter '*.md' -File -ErrorAction SilentlyContinue).Count
    $binPayload = 0
    if (Test-Path -LiteralPath $bin -PathType Container) {
        $binPayload = @(Get-ChildItem -LiteralPath $bin -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Extension -ne '.ps1' }).Count
    }
    $dirsMissing = @($needDir | Where-Object {
        -not (Test-Path -LiteralPath (Join-Path $pkg $_.Path) -PathType Container) }).Count
    $scriptsOnly = ($binPayload -eq 0) -and ($dirsMissing -eq $needDir.Count) -and ($mdCount -ge 1)
    if ($markerHits.Count -gt 0 -or $scriptsOnly) { $isSourceArchive = $true }
}

if ($missing.Count -gt 0) {
    if ($isSourceArchive) {
        Line
        Write-Host '==============================================' -ForegroundColor Yellow
        Write-Host ' This is not the release package.' -ForegroundColor Yellow
        Write-Host '==============================================' -ForegroundColor Yellow
        Line
        Write-Host 'This is the source archive from the repository page, not the release package.'
        Write-Host 'It contains only documentation and scripts. Download the ZIP from:'
        Line
        Write-Host '  https://github.com/Gatewayzero/larp-zer0-amd/releases/latest' -ForegroundColor Cyan
        Line
        Write-Host 'After downloading, extract it and run setup.cmd again.'
        Line
        Write-Host 'Nothing was started.'
        Line
        exit 1
    }
    Fail ("The package is incomplete - missing components: " + $missing.Count + " (see [missing] above).") `
        'Extract the ZIP again and keep all folders (Windows Explorer: "Extract All...").' 1
}

# ---------------------------------------------------------------- 3. Game folder
Head '3/5  Game folder'

$gameFile = Join-Path $pkg 'game-dir.txt'
$titleExe = 'game_scarlett_master.exe'
$gamePath = ''

function Test-GameDir([string]$dir) {
    if (-not $dir) { return $false }
    return (Test-Path -LiteralPath (Join-Path $dir $titleExe) -PathType Leaf)
}

if ($GameDir) {
    $gamePath = $GameDir
    Info ("Given: " + $gamePath)
} elseif (Test-Path -LiteralPath $gameFile -PathType Leaf) {
    $old = (Get-Content -LiteralPath $gameFile -TotalCount 1)
    if ($old) { $old = $old.Trim().TrimStart([char]0xFEFF) }
    if ($old -and (Test-GameDir $old)) {
        $gamePath = $old
        Ok ("already set: " + $old)
        Info 'Another folder? setup.cmd -GameDir "D:\Path\To\Game"'
    } else {
        Info ("game-dir.txt points to a folder without " + $titleExe + ":")
        Info ("  " + $old)
        Info 'The path will be set again.'
    }
}

if (-not $gamePath) {
    $picked = ''
    if ($NoPrompt) {
        Fail 'no game folder given (-NoPrompt, no dialog).' `
            'Call it with a path: setup.cmd -GameDir "D:\Path\To\GameFolder"' 2
    }
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = 'Choose the folder that contains ' + $titleExe
        $dlg.ShowNewFolderButton = $false
        if ($env:USERPROFILE) { $dlg.SelectedPath = $env:USERPROFILE }
        Write-Host '  A folder dialog opens. Choose the game folder,'
        Write-Host '  the one with ' -NoNewline; Write-Host $titleExe -NoNewline
        Write-Host ' at the top level.'
        $res = $dlg.ShowDialog()
        if ($res -eq [System.Windows.Forms.DialogResult]::OK) { $picked = $dlg.SelectedPath }
    } catch {
        Info 'No folder dialog available (no desktop?). You will be asked for the path.'
    }

    if (-not $picked) {
        Line
        Write-Host '  Enter the game folder as a path (copy it from the Explorer address bar).'
        Write-Host '  Press Enter without input to cancel.'
        $picked = Read-Host '  Game folder'
        if (-not $picked) { Fail 'no game folder given.' 'Nothing was changed; run setup.cmd again once you have the path.' 2 }
    }
    $gamePath = $picked
}

Line
Write-Host '  Calling configure.ps1 (writes game-dir.txt into the package folder):'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $bin 'configure.ps1') -GameDir $gamePath
$cfgRc = $LASTEXITCODE
if ($cfgRc -ne 0) {
    Line
    Write-Host ("ERROR: configure.ps1 exited with code " + $cfgRc + ".") -ForegroundColor Red
    Write-Host 'The game folder was not set. The message above states the reason.'
    Line
    exit $cfgRc
}
Ok 'Game folder set'

# ---------------------------------------------------------------- 4. Preflight
Head '4/5  Preflight (start.ps1 -Check, starts nothing)'

$checkOut = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $pkg 'start.ps1') -Check 2>&1
$checkRc = $LASTEXITCODE
$checkOut | ForEach-Object { Info ([string]$_) }
if ($checkRc -ne 0) {
    Fail ("The preflight failed with code " + $checkRc + ".") `
        'The lines above state the cause. Common ones: a folder without game_scarlett_master.exe, or missing package files.' 1
}
Ok 'Preflight passed (exit 0)'

# ---------------------------------------------------------------- 5. Shortcut
Head '5/5  Desktop shortcut'

if ($Shortcut) {
    try {
        $desktop = [Environment]::GetFolderPath('Desktop')
        $lnk = Join-Path $desktop 'larp-Zer0-AMD.lnk'
        $sh = New-Object -ComObject WScript.Shell
        $sc = $sh.CreateShortcut($lnk)
        $sc.TargetPath = Join-Path $pkg 'start.cmd'
        $sc.WorkingDirectory = $pkg
        $sc.IconLocation = ($larp + ',0')
        $sc.Description = 'Start larp-Zer0-AMD'
        $sc.Save()
        if (Test-Path -LiteralPath $lnk) { Ok ("created: " + $lnk) }
        else { No 'The shortcut could not be created.' }
    } catch {
        No ("Shortcut not created: " + $_.Exception.Message)
        Info 'Without -Shortcut, start.cmd in the package folder does the same job.'
    }
} else {
    Info 'Not requested. setup.cmd -Shortcut creates a shortcut.'
}

# ---------------------------------------------------------------- Summary
$gameNow = ''
if (Test-Path -LiteralPath $gameFile -PathType Leaf) {
    $gameNow = (Get-Content -LiteralPath $gameFile -TotalCount 1)
    if ($gameNow) { $gameNow = $gameNow.Trim().TrimStart([char]0xFEFF) }
}

Line
Write-Host '==============================================' -ForegroundColor Green
Write-Host ' Done.' -ForegroundColor Green
Write-Host '==============================================' -ForegroundColor Green
Line
Write-Host 'Checked:'
Write-Host '  - Windows 10/11, 64-bit'
Write-Host '  - package files: larp.exe, D3D12, fsr, xess, shader-replace, config'
Write-Host '  - game folder contains game_scarlett_master.exe'
Write-Host '  - preflight (start.ps1 -Check) without errors'
Line
Write-Host 'Game folder: ' -NoNewline
Write-Host $gameNow -ForegroundColor White
Line
Write-Host 'Start: ' -NoNewline
Write-Host 'double-click start.cmd' -ForegroundColor Yellow -NoNewline
Write-Host '  (or the shortcut on the desktop).'
Write-Host 'In game, F10 opens the image menu: frame rate, upscaler, frame generation.'
Line
Write-Host 'Useful:'
Write-Host '  start.cmd -Check     shows all paths, starts nothing'
Write-Host '  start.cmd -Measure   writes logs\frames-<time>.csv (one row per frame)'
Write-Host '  start.cmd -Force     also starts when an instance is already running'
Line
Write-Host 'Read on: SETUP.md (quickstart, error table), README.md (details).'
Line
exit 0
