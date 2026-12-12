# larp-Zer0-AMD - start.ps1
#
# Startet das Spiel mit diesem Paket. Konfiguration:
#   game-dir.txt          Spieleordner (schreibt configure.cmd)
#   config\options.ini    Bildrate, Stream-Budget, FSR-FG-Version
#   config\settings.ini   Titel-Einstellungen + Layer-Optionen (Vorgabe, wird beim
#                         ersten Start nach data\7952987A\settings.ini kopiert)
#   config\user.env       restliche Layer-Schalter, gewinnt gegen alles oben
#
# Das Paket schreibt nur in seinen eigenen Ordner: data\, cache\, logs\.
# Der Spieleordner bleibt unveraendert.
#
# Reihenfolge der Umgebung (wie beim Original-Starter):
#   feste Pfade -> config\options.ini -> config\user.env (gewinnt)
#
# Schalter:
#   -Check     zeigt die aufgeloesten Pfade und Variablen, startet nichts
#   -Measure   schreibt ein Frame-Log nach logs\frames-<Zeit>.csv
#   -Force     startet auch, wenn schon ein larp-Prozess laeuft
#   -Extra     weitere Argumente, unveraendert an larp.exe (z. B. -Extra "--foo")

param(
    [switch]$Measure,
    [switch]$Check,
    [switch]$Force,
    [string]$Extra = ''
)

$ErrorActionPreference = 'Stop'

$pkg  = $PSScriptRoot
$bin  = Join-Path $pkg 'bin'
$larp = Join-Path $bin 'larp.exe'
$logs = Join-Path $pkg 'logs'
$data = Join-Path $pkg 'data'
$cache = Join-Path $pkg 'cache'
$titleId = '7952987A'   # Titel-ID des Spiels (kein persoenlicher Pfad), vom Layer benutzt

function Stop-With([string]$message, [string]$hint = '', [int]$code = 1) {
    Write-Host ''
    Write-Host "FEHLER: $message" -ForegroundColor Red
    if ($hint) { Write-Host $hint }
    Write-Host ''
    exit $code
}

if (-not (Test-Path -LiteralPath $larp -PathType Leaf)) {
    Stop-With "bin\larp.exe fehlt: $larp" 'Das Paket ist unvollstaendig entpackt. ZIP erneut entpacken (alle Dateien).' 1
}

# --- Spieleordner (game-dir.txt, geschrieben von configure.cmd) ---
$gameFile = Join-Path $pkg 'game-dir.txt'
if (-not (Test-Path -LiteralPath $gameFile -PathType Leaf)) {
    Stop-With 'game-dir.txt fehlt - der Spieleordner ist noch nicht eingetragen.' `
        "Einmal ausfuehren:`n  configure.cmd`noder`n  configure.cmd -GameDir `"D:\Pfad\zum\Spieleordner`"" 2
}

$gameDir = Get-Content -LiteralPath $gameFile -TotalCount 1
if ($gameDir) { $gameDir = $gameDir.Trim().TrimStart([char]0xFEFF) }
if (-not $gameDir) {
    Stop-With "game-dir.txt ist leer: $gameFile" 'configure.cmd erneut ausfuehren.' 2
}

$title = Join-Path $gameDir 'game_scarlett_master.exe'
if (-not (Test-Path -LiteralPath $title -PathType Leaf)) {
    Stop-With "Der eingetragene Spieleordner enthaelt keine game_scarlett_master.exe:`n  $gameDir" `
        "Laufwerk nicht verbunden oder Ordner verschoben? configure.cmd erneut ausfuehren und den Pfad neu setzen." 2
}

# --- config\options.ini (gleiche Schluessel und Pruefungen wie im Original) ---
$opt = @{ frame_rate = '30'; stream_budget = 'default'; fsr_fg_version = 'default' }
$iniPath = Join-Path $pkg 'config\options.ini'
if (Test-Path -LiteralPath $iniPath) {
    foreach ($line in Get-Content -LiteralPath $iniPath) {
        $t = ($line -replace '[;#].*$', '').Trim()
        if (-not $t) { continue }
        $k, $v = $t -split '=', 2 | ForEach-Object { $_.Trim().ToLowerInvariant() }
        if ($null -eq $v -or -not $opt.ContainsKey($k)) { Write-Warning "options.ini: unbekannt: $line"; continue }
        $opt[$k] = $v
    }
}
if ($opt['frame_rate'] -notin '30', '40', '60') {
    Stop-With "options.ini: frame_rate ist 30, 40 oder 60, nicht $($opt['frame_rate'])" 'config\options.ini korrigieren.' 3
}
if ($opt['stream_budget'] -notmatch '^(default|[1-9][0-9]{0,6})$') {
    Stop-With "options.ini: stream_budget ist default oder eine MB-Zahl, nicht $($opt['stream_budget'])" 'config\options.ini korrigieren.' 3
}
if ($opt['fsr_fg_version'] -notmatch '^(default|[0-9]+(\.[0-9]+){0,2})$') {
    Stop-With "options.ini: fsr_fg_version ist default oder eine Version, nicht $($opt['fsr_fg_version'])" 'config\options.ini korrigieren.' 3
}

# --- Pfade: alles relativ zu diesem Skript, nichts ausserhalb des Pakets ---
# -Check legt nichts an: Ordner und die Kopie der Vorgabe entstehen erst beim Start.
if (-not $Check) {
    New-Item -ItemType Directory -Force $data  | Out-Null
    New-Item -ItemType Directory -Force $cache | Out-Null
    New-Item -ItemType Directory -Force $logs  | Out-Null
}

$env:LARP_DATA_DIR       = $data
$env:LARP_CACHE_DIR      = $cache
$env:LARP_FSR_PATH       = Join-Path $bin 'fsr'
$env:LARP_XESS_PATH      = Join-Path $bin 'xess'
$env:LARP_SHADER_REPLACE = Join-Path $bin 'shader-replace'
$env:LARP_FRAME_RATE     = $opt['frame_rate']
if ($opt['fsr_fg_version'] -ne 'default') { $env:LARP_FSR_FG_VERSION = $opt['fsr_fg_version'] }

if (-not (Test-Path -LiteralPath $env:LARP_SHADER_REPLACE -PathType Container)) {
    Write-Warning "bin\shader-replace fehlt - das Paket ist unvollstaendig; der Titel laeuft ohne Ersatzshader."
}
if (-not (Test-Path -LiteralPath (Join-Path $env:LARP_XESS_PATH 'libxess_fg.dll'))) {
    Write-Warning "bin\xess\libxess_fg.dll fehlt - Frame Generation per XeSS faellt aus; im F10-Menue auf fsr stellen."
}

# --- Vorgabe-Einstellungen auslegen (nur wenn noch keine eigene Kopie existiert) ---
$settingsCopy = Join-Path $data "$titleId\settings.ini"
$settingsSrc  = Join-Path $pkg 'config\settings.ini'
if (-not $Check -and -not (Test-Path -LiteralPath $settingsCopy) -and (Test-Path -LiteralPath $settingsSrc)) {
    $dir = Split-Path -Parent $settingsCopy
    New-Item -ItemType Directory -Force $dir | Out-Null
    Copy-Item -LiteralPath $settingsSrc -Destination $settingsCopy
    Write-Host "Vorgabe-Einstellungen angelegt: $settingsCopy"
}
# Gelesen wird die Kopie; solange es sie nicht gibt (z. B. bei -Check), die Vorgabe.
$settingsRead = if (Test-Path -LiteralPath $settingsCopy) { $settingsCopy } else { $settingsSrc }

# --- config\user.env (gewinnt gegen alles oben) ---
$cfg = Join-Path $pkg 'config\user.env'
if (-not (Test-Path -LiteralPath $cfg)) {
    Stop-With "config\user.env fehlt: $cfg" 'Das Paket ist unvollstaendig entpackt.' 1
}
$applied = 0
foreach ($line in Get-Content -LiteralPath $cfg) {
    $t = $line.Trim()
    if (-not $t -or $t -match '^[#;]') { continue }
    if ($t -notmatch '^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
        Write-Warning "user.env: keine NAME=wert-Zeile: $line"; continue
    }
    $name = $Matches[1]; $value = $Matches[2].Trim()
    if ($value -match '^"(.*)"$' -or $value -match "^'(.*)'$") { $value = $Matches[1] }
    if ($value) { Set-Item -LiteralPath "env:$name" -Value $value; $applied++ }
    elseif (Test-Path -LiteralPath "env:$name") { Remove-Item -LiteralPath "env:$name" }
}

# --- Frame-Log (nur mit -Measure) ---
if ($Measure) {
    $env:LARP_FRAME_LOG = Join-Path $logs ("frames-" + (Get-Date -Format 'yyyyMMdd-HHmmss') + ".csv")
    Write-Host "Frame-Log: $env:LARP_FRAME_LOG"
}

# --- Startzeile des Titels ---
# Der Titelpfad wird gequotet: ungequotet zerlegt Start-Process ihn an Leerzeichen.
$argv = @('run', "`"$title`"", '--execute')
if ($opt['stream_budget'] -ne 'default') { $argv += @('--stream-budget', $opt['stream_budget']) }
$argv += '--'; $argv += '-skipToIIS'
if ($Extra) { $argv += $Extra.Split(' ') }

Write-Host 'larp-Zer0-AMD (AMD-Zweig: FSR + XeSS)'
Write-Host ("Paket:    {0}" -f $pkg)
Write-Host ("Binary:   {0}" -f (Split-Path -Leaf $larp))
Write-Host ("Titel:    {0}" -f $title)
Write-Host ("Daten:    {0}" -f $data)
Write-Host ("Cache:    {0}" -f $cache)
Write-Host ("Schalter: {0} aus config\user.env" -f $applied)

# Anzeige: Umgebung gewinnt, sonst steht der Wert in der ausgelegten settings.ini
function Get-SettingValue([string]$file, [string]$key) {
    if (-not (Test-Path -LiteralPath $file)) { return 'default' }
    foreach ($line in Get-Content -LiteralPath $file) {
        $t = ($line -replace '[;#].*$', '').Trim()
        if ($t -match "^(?i)$key\s*=\s*(.+)$") { return $Matches[1].Trim() }
    }
    return 'default'
}
$shownFg  = if ($env:LARP_FRAME_GENERATION) { $env:LARP_FRAME_GENERATION } else { Get-SettingValue $settingsRead 'frame_generation' }
$shownGen = if ($env:LARP_FRAME_GENERATOR)  { $env:LARP_FRAME_GENERATOR }  else { Get-SettingValue $settingsRead 'frame_generator' }
$shownUp  = if ($env:LARP_UPSCALER)         { $env:LARP_UPSCALER }         else { Get-SettingValue $settingsRead 'upscaler' }
Write-Host ("Cap {0} fps | FG {1} ({2}) | Upscaler {3} | Frame-Log {4}" -f `
    $env:LARP_FRAME_RATE, $shownFg, $shownGen, $shownUp, `
    $(if ($env:LARP_FRAME_LOG) { 'an' } else { 'aus' }))

if ($Check) {
    Write-Host ''
    Write-Host 'Pfade (kein Spielstart, -Check):'
    Write-Host ("  {0,-24} {1}" -f 'Spiel',        $gameDir)
    Write-Host ("  {0,-24} {1}" -f 'game-dir.txt', $gameFile)
    Write-Host ("  {0,-24} {1}" -f 'larp.exe',     $larp)
    Write-Host ("  {0,-24} {1}" -f 'data',         $env:LARP_DATA_DIR)
    Write-Host ("  {0,-24} {1}" -f 'settings.ini', $settingsCopy)
    Write-Host ("  {0,-24} {1}" -f 'cache',        $env:LARP_CACHE_DIR)
    Write-Host ("  {0,-24} {1}" -f 'logs',         $logs)
    Write-Host ("  {0,-24} {1}" -f 'fsr',          $env:LARP_FSR_PATH)
    Write-Host ("  {0,-24} {1}" -f 'xess',         $env:LARP_XESS_PATH)
    Write-Host ("  {0,-24} {1}" -f 'shader',       $env:LARP_SHADER_REPLACE)

    Write-Host ''
    Write-Host 'Aufgeloeste LARP_*-Variablen (kein Spielstart, -Check):'
    Get-ChildItem env:LARP_* | Sort-Object Name | ForEach-Object {
        Write-Host ("  {0,-32} {1}" -f $_.Name, $_.Value)
    }
    Write-Host ''
    Write-Host 'Kommandozeile (kein Spielstart, -Check):'
    Write-Host ("  {0} {1}" -f (Split-Path -Leaf $larp), ($argv -join ' '))
    exit 0
}

# --- Doppelstart verhindern: zwei Instanzen teilen Logs, Cache und Daten ---
$running = @(Get-Process -Name 'larp' -ErrorAction SilentlyContinue)
if ($running.Count -gt 0 -and -not $Force) {
    Stop-With ("larp laeuft bereits (PID {0})." -f $running[0].Id) 'Nochmal starten nur mit -Force.' 4
}

$p = Start-Process -FilePath $larp -ArgumentList $argv -NoNewWindow -PassThru `
    -RedirectStandardOutput (Join-Path $logs 'play.log') `
    -RedirectStandardError  (Join-Path $logs 'play.log.err')
$null = $p.Handle
$p.WaitForExit()
if (Test-Path -LiteralPath (Join-Path $logs 'play.log.err')) {
    Get-Content -LiteralPath (Join-Path $logs 'play.log.err') | Add-Content -LiteralPath (Join-Path $logs 'play.log')
    Remove-Item -LiteralPath (Join-Path $logs 'play.log.err')
}
Write-Host ("exit {0}  (Log: {1})" -f $p.ExitCode, (Join-Path $logs 'play.log'))
exit $p.ExitCode
