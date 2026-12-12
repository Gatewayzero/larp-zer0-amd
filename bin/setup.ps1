# larp-Zer0-AMD - setup.ps1
#
# Einmal-Assistent fuer Einsteiger. Prueft den Rechner, prueft das Paket, traegt
# den Spieleordner ein, macht den Preflight und legt auf Wunsch eine
# Desktop-Verknuepfung an. Aendert nichts ausserhalb des Paketordners
# (Ausnahme: die Verknuepfung auf dem Desktop, nur mit -Shortcut).
#
# Aufruf:
#   setup.cmd                       fragt nach dem Spieleordner (Dialog)
#   setup.cmd -GameDir "D:\Spiele"  ohne Nachfrage
#   setup.cmd -Shortcut             zusaetzlich Verknuepfung auf den Desktop
#
# Exit-Codes (wie bin\configure.ps1):
#   0 = alles eingerichtet und geprueft
#   1 = Voraussetzung fehlt (Windows-Version, 64 Bit, Paketdateien, Preflight)
#   2 = kein Spieleordner angegeben / abgebrochen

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
function Ok   { param([string]$t) Write-Host ("  [ok]    " + $t) -ForegroundColor Green }
function No   { param([string]$t) Write-Host ("  [fehlt] " + $t) -ForegroundColor Red }
function Info { param([string]$t) Write-Host ("          " + $t) -ForegroundColor DarkGray }
function Head { param([string]$t) Line; Write-Host $t -ForegroundColor Cyan }

function Fail([string]$message, [string]$hint = '', [int]$code = 1) {
    Line
    Write-Host ("FEHLER: " + $message) -ForegroundColor Red
    if ($hint) { Line $hint }
    Line
    Write-Host 'Es wurde nichts gestartet. Nach dem Beheben setup.cmd erneut ausfuehren.'
    Line
    exit $code
}

Line
Write-Host '==============================================' -ForegroundColor Cyan
Write-Host ' larp-Zer0-AMD - Einrichtung fuer Einsteiger' -ForegroundColor Cyan
Write-Host '==============================================' -ForegroundColor Cyan
Info ("Paketordner: " + $pkg)

# ---------------------------------------------------------------- 1. Rechner
Head '1/5  Windows und Prozessor'

$os = [Environment]::OSVersion.Version
$build = $os.Build
if ([Environment]::Is64BitOperatingSystem) { Ok 'Windows 64 Bit' } else { No 'Windows 32 Bit' }
Ok ("Windows " + $os.Major + "." + $os.Minor + " (Build " + $build + ")")

if (-not [Environment]::Is64BitOperatingSystem) {
    Fail 'Dieses Paket braucht ein 64-Bit-Windows. Auf 32-Bit-Windows laeuft der Layer nicht.' `
        'Windows 10/11 x64 ist die Voraussetzung; 32-Bit laesst sich nicht nachruesten.' 1
}
if ($build -lt 10240) {
    Fail ("Windows Build " + $build + " ist zu alt.") 'Erforderlich ist Windows 10 (Build 10240) oder Windows 11.' 1
}
if ($build -lt 22000) {
    Info 'Windows 10 erkannt. Der Layer laeuft darauf, ist aber auf Windows 11 gemessen.'
} else {
    Info 'Windows 11 erkannt.'
}
if (-not [Environment]::Is64BitProcess) {
    Info 'Hinweis: dieses PowerShell laeuft als 32-Bit-Prozess; die x64-DLLs werden trotzdem korrekt geladen.'
}
if ($env:PROCESSOR_ARCHITECTURE -and $env:PROCESSOR_ARCHITECTURE -notmatch 'AMD64|ARM64') {
    Info ("Prozessorarchitektur: " + $env:PROCESSOR_ARCHITECTURE)
}

# ---------------------------------------------------------------- 2. Paketdateien
Head '2/5  Paketdateien'

$needFile = @(
    @{ Path = 'bin\larp.exe';                        Pflicht = $true;  Was = 'der Layer (14,4 MB)' },
    @{ Path = 'bin\configure.ps1';                   Pflicht = $true;  Was = 'Einrichtung des Spieleordners' },
    @{ Path = 'start.ps1';                           Pflicht = $true;  Was = 'Starter' },
    @{ Path = 'config\options.ini';                  Pflicht = $true;  Was = 'Bildrate, Stream-Budget' },
    @{ Path = 'config\settings.ini';                 Pflicht = $true;  Was = 'Vorgabe-Einstellungen' },
    @{ Path = 'config\user.env';                     Pflicht = $true;  Was = 'Layer-Schalter' }
)
$needDir = @(
    @{ Path = 'bin\D3D12';           Was = 'DirectX-12-Laufzeit (Agility SDK)' },
    @{ Path = 'bin\fsr';             Was = 'AMD FidelityFX (FSR, Frame Generation)' },
    @{ Path = 'bin\xess';            Was = 'Intel XeSS (Frame Generation)' },
    @{ Path = 'bin\shader-replace';  Was = '158 Ersatzshader' }
)

$missing = @()
foreach ($n in $needFile) {
    $p = Join-Path $pkg $n.Path
    if (Test-Path -LiteralPath $p -PathType Leaf) { Ok ($n.Path + '  (' + $n.Was + ')') }
    else { No ($n.Path + '  (' + $n.Was + ')'); $missing += $n.Path }
}
foreach ($n in $needDir) {
    $p = Join-Path $pkg $n.Path
    if (Test-Path -LiteralPath $p -PathType Container) {
        $count = @(Get-ChildItem -LiteralPath $p -File -ErrorAction SilentlyContinue).Count
        Ok ($n.Path + '\  (' + $count + ' Dateien, ' + $n.Was + ')')
        if ($n.Path -eq 'bin\shader-replace' -and $count -lt 100) {
            Info 'Es sind deutlich weniger Ersatzshader als erwartet (Soll: 158).'
        }
    } else { No ($n.Path + '\  (' + $n.Was + ')'); $missing += ($n.Path + '\') }
}

if ($missing.Count -gt 0) {
    Fail ("Das Paket ist unvollstaendig - es fehlen " + $missing.Count + " Bestandteile (siehe [fehlt] oben).") `
        'Das ZIP erneut entpacken und dabei alle Ordner mitnehmen (Windows-Entpacker: "Extrahieren nach...").' 1
}

# ---------------------------------------------------------------- 3. Spieleordner
Head '3/5  Spieleordner'

$gameFile = Join-Path $pkg 'game-dir.txt'
$titleExe = 'game_scarlett_master.exe'
$gamePath = ''

function Test-GameDir([string]$dir) {
    if (-not $dir) { return $false }
    return (Test-Path -LiteralPath (Join-Path $dir $titleExe) -PathType Leaf)
}

if ($GameDir) {
    $gamePath = $GameDir
    Info ("Vorgegeben: " + $gamePath)
} elseif (Test-Path -LiteralPath $gameFile -PathType Leaf) {
    $old = (Get-Content -LiteralPath $gameFile -TotalCount 1)
    if ($old) { $old = $old.Trim().TrimStart([char]0xFEFF) }
    if ($old -and (Test-GameDir $old)) {
        $gamePath = $old
        Ok ("bereits eingetragen: " + $old)
        Info 'Anderer Ordner? setup.cmd -GameDir "D:\Pfad\zum\Spiel"'
    } else {
        Info ("game-dir.txt zeigt auf einen Ordner ohne " + $titleExe + ":")
        Info ("  " + $old)
        Info 'Der Pfad wird jetzt neu gesetzt.'
    }
}

if (-not $gamePath) {
    $picked = ''
    if ($NoPrompt) {
        Fail 'kein Spieleordner angegeben (-NoPrompt, kein Dialog).' `
            'Aufruf mit Pfad: setup.cmd -GameDir "D:\Pfad\zum\Spieleordner"' 2
    }
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = 'Ordner waehlen, in dem ' + $titleExe + ' liegt'
        $dlg.ShowNewFolderButton = $false
        if ($env:USERPROFILE) { $dlg.SelectedPath = $env:USERPROFILE }
        Write-Host '  Es oeffnet sich ein Ordner-Dialog. Waehle den Spieleordner,'
        Write-Host '  also den Ordner mit ' -NoNewline; Write-Host $titleExe -NoNewline
        Write-Host ' auf oberster Ebene.'
        $res = $dlg.ShowDialog()
        if ($res -eq [System.Windows.Forms.DialogResult]::OK) { $picked = $dlg.SelectedPath }
    } catch {
        Info 'Kein Ordner-Dialog verfuegbar (kein Desktop?). Es wird der Pfad abgefragt.'
    }

    if (-not $picked) {
        Line
        Write-Host '  Spieleordner als Pfad eingeben (im Explorer die Adresszeile kopieren).'
        Write-Host '  Enter ohne Eingabe bricht ab.'
        $picked = Read-Host '  Spieleordner'
        if (-not $picked) { Fail 'kein Spieleordner angegeben.' 'Nichts wurde geaendert; setup.cmd erneut starten, wenn der Pfad vorliegt.' 2 }
    }
    $gamePath = $picked
}

Line
Write-Host '  configure.ps1 wird aufgerufen (schreibt game-dir.txt im Paketordner):'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $bin 'configure.ps1') -GameDir $gamePath
$cfgRc = $LASTEXITCODE
if ($cfgRc -ne 0) {
    Line
    Write-Host ("FEHLER: configure.ps1 endete mit Code " + $cfgRc + ".") -ForegroundColor Red
    Write-Host 'Der Spieleordner wurde nicht eingetragen. Die Meldung oben nennt den Grund.'
    Line
    exit $cfgRc
}
Ok 'Spieleordner eingetragen'

# ---------------------------------------------------------------- 4. Preflight
Head '4/5  Preflight (start.ps1 -Check, startet nichts)'

$checkOut = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $pkg 'start.ps1') -Check 2>&1
$checkRc = $LASTEXITCODE
$checkOut | ForEach-Object { Info ([string]$_) }
if ($checkRc -ne 0) {
    Fail ("Der Preflight ist mit Code " + $checkRc + " gescheitert.") `
        'Die Zeilen oben nennen die Ursache. Haeufig: Ordner ohne game_scarlett_master.exe oder fehlende Paketdateien.' 1
}
Ok 'Preflight bestanden (Exit 0)'

# ---------------------------------------------------------------- 5. Verknuepfung
Head '5/5  Desktop-Verknuepfung'

if ($Shortcut) {
    try {
        $desktop = [Environment]::GetFolderPath('Desktop')
        $lnk = Join-Path $desktop 'larp-Zer0-AMD starten.lnk'
        $sh = New-Object -ComObject WScript.Shell
        $sc = $sh.CreateShortcut($lnk)
        $sc.TargetPath = Join-Path $pkg 'start.cmd'
        $sc.WorkingDirectory = $pkg
        $sc.IconLocation = ($larp + ',0')
        $sc.Description = 'larp-Zer0-AMD starten'
        $sc.Save()
        if (Test-Path -LiteralPath $lnk) { Ok ("angelegt: " + $lnk) }
        else { No 'Verknuepfung konnte nicht angelegt werden.' }
    } catch {
        No ("Verknuepfung nicht angelegt: " + $_.Exception.Message)
        Info 'Ohne -Shortcut startet start.cmd im Paketordner genauso.'
    }
} else {
    Info 'Nicht angefordert. Mit setup.cmd -Shortcut wird eine Verknuepfung angelegt.'
}

# ---------------------------------------------------------------- Zusammenfassung
$gameNow = ''
if (Test-Path -LiteralPath $gameFile -PathType Leaf) {
    $gameNow = (Get-Content -LiteralPath $gameFile -TotalCount 1)
    if ($gameNow) { $gameNow = $gameNow.Trim().TrimStart([char]0xFEFF) }
}

Line
Write-Host '==============================================' -ForegroundColor Green
Write-Host ' Fertig.' -ForegroundColor Green
Write-Host '==============================================' -ForegroundColor Green
Line
Write-Host 'Geprueft:'
Write-Host '  - Windows 10/11, 64 Bit'
Write-Host '  - Paketdateien: larp.exe, D3D12, fsr, xess, shader-replace, config'
Write-Host '  - Spieleordner enthaelt game_scarlett_master.exe'
Write-Host '  - Preflight (start.ps1 -Check) ohne Fehler'
Line
Write-Host 'Spieleordner: ' -NoNewline
Write-Host $gameNow -ForegroundColor White
Line
Write-Host 'Starten: ' -NoNewline
Write-Host 'start.cmd doppelklicken' -ForegroundColor Yellow -NoNewline
Write-Host '  (oder die Verknuepfung auf dem Desktop).'
Write-Host 'Im Spiel zeigt F10 das Bild-Menue: Bildrate, Upscaler, Frame Generation.'
Line
Write-Host 'Nuetzlich:'
Write-Host '  start.cmd -Check     zeigt alle Pfade, startet nichts'
Write-Host '  start.cmd -Measure   schreibt logs\frames-<Zeit>.csv (eine Zeile je Frame)'
Write-Host '  start.cmd -Force     startet auch, wenn schon eine Instanz laeuft'
Line
Write-Host 'Weiterlesen: SETUP.md (Quickstart, Fehlertabelle), README.md (Details).'
Line
exit 0
