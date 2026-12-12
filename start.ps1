# larp-Zer0-AMD - start.ps1
#
# Starts the game with this package. Configuration:
#   game-dir.txt          game folder (written by configure.cmd)
#   config\options.ini    frame rate, stream budget, FSR FG version
#   config\settings.ini   title settings + layer options (defaults, copied to
#                         data\7952987A\settings.ini on first start)
#   config\user.env       remaining layer switches, wins over everything above
#
# The package only writes into its own folder: data\, cache\, logs\.
# The game folder stays untouched.
#
# Environment order (same as the original starter):
#   fixed paths -> config\options.ini -> config\user.env (wins)
#
# Switches:
#   -Check     shows the resolved paths and variables, starts nothing
#   -Measure   writes a frame log to logs\frames-<time>.csv
#   -Force     starts even if a larp process is already running
#   -Extra     additional arguments, passed unchanged to larp.exe (e.g. -Extra "--foo")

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
$titleId = '7952987A'   # title ID of the game (not a personal path), used by the layer

function Stop-With([string]$message, [string]$hint = '', [int]$code = 1) {
    Write-Host ''
    Write-Host "ERROR: $message" -ForegroundColor Red
    if ($hint) { Write-Host $hint }
    Write-Host ''
    exit $code
}

if (-not (Test-Path -LiteralPath $larp -PathType Leaf)) {
    Stop-With "bin\larp.exe is missing: $larp" 'The package was not fully extracted. Extract the ZIP again (all files).' 1
}

# --- Game folder (game-dir.txt, written by configure.cmd) ---
$gameFile = Join-Path $pkg 'game-dir.txt'
if (-not (Test-Path -LiteralPath $gameFile -PathType Leaf)) {
    Stop-With 'game-dir.txt is missing - the game folder has not been set yet.' `
        "Run it once:`n  configure.cmd`nor`n  configure.cmd -GameDir `"D:\Path\to\game folder`"" 2
}

$gameDir = Get-Content -LiteralPath $gameFile -TotalCount 1
if ($gameDir) { $gameDir = $gameDir.Trim().TrimStart([char]0xFEFF) }
if (-not $gameDir) {
    Stop-With "game-dir.txt is empty: $gameFile" 'Run configure.cmd again.' 2
}

$title = Join-Path $gameDir 'game_scarlett_master.exe'
if (-not (Test-Path -LiteralPath $title -PathType Leaf)) {
    Stop-With "The configured game folder does not contain game_scarlett_master.exe:`n  $gameDir" `
        "Drive not connected or folder moved? Run configure.cmd again and set the path again." 2
}

# --- config\options.ini (same keys and checks as the original) ---
$opt = @{ frame_rate = '30'; stream_budget = 'default'; fsr_fg_version = 'default' }
$iniPath = Join-Path $pkg 'config\options.ini'
if (Test-Path -LiteralPath $iniPath) {
    foreach ($line in Get-Content -LiteralPath $iniPath) {
        $t = ($line -replace '[;#].*$', '').Trim()
        if (-not $t) { continue }
        $k, $v = $t -split '=', 2 | ForEach-Object { $_.Trim().ToLowerInvariant() }
        if ($null -eq $v -or -not $opt.ContainsKey($k)) { Write-Warning "options.ini: unknown: $line"; continue }
        $opt[$k] = $v
    }
}
if ($opt['frame_rate'] -notin '30', '40', '60') {
    Stop-With "options.ini: frame_rate is 30, 40 or 60, not $($opt['frame_rate'])" 'Fix config\options.ini.' 3
}
if ($opt['stream_budget'] -notmatch '^(default|[1-9][0-9]{0,6})$') {
    Stop-With "options.ini: stream_budget is default or a MB number, not $($opt['stream_budget'])" 'Fix config\options.ini.' 3
}
if ($opt['fsr_fg_version'] -notmatch '^(default|[0-9]+(\.[0-9]+){0,2})$') {
    Stop-With "options.ini: fsr_fg_version is default or a version, not $($opt['fsr_fg_version'])" 'Fix config\options.ini.' 3
}

# --- Paths: everything relative to this script, nothing outside the package ---
# -Check creates nothing: folders and the copy of the defaults are only created on start.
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
    Write-Warning "bin\shader-replace is missing - the package is incomplete; the title runs without replacement shaders."
}
if (-not (Test-Path -LiteralPath (Join-Path $env:LARP_XESS_PATH 'libxess_fg.dll'))) {
    Write-Warning "bin\xess\libxess_fg.dll is missing - Frame Generation via XeSS is unavailable; set fsr in the F10 menu."
}

# --- Lay out the default settings (only if no own copy exists yet) ---
$settingsCopy = Join-Path $data "$titleId\settings.ini"
$settingsSrc  = Join-Path $pkg 'config\settings.ini'
if (-not $Check -and -not (Test-Path -LiteralPath $settingsCopy) -and (Test-Path -LiteralPath $settingsSrc)) {
    $dir = Split-Path -Parent $settingsCopy
    New-Item -ItemType Directory -Force $dir | Out-Null
    Copy-Item -LiteralPath $settingsSrc -Destination $settingsCopy
    Write-Host "Default settings created: $settingsCopy"
}
# The copy is read; as long as it does not exist (e.g. with -Check), the defaults are used.
$settingsRead = if (Test-Path -LiteralPath $settingsCopy) { $settingsCopy } else { $settingsSrc }

# --- config\user.env (wins over everything above) ---
$cfg = Join-Path $pkg 'config\user.env'
if (-not (Test-Path -LiteralPath $cfg)) {
    Stop-With "config\user.env is missing: $cfg" 'The package was not fully extracted.' 1
}
$applied = 0
foreach ($line in Get-Content -LiteralPath $cfg) {
    $t = $line.Trim()
    if (-not $t -or $t -match '^[#;]') { continue }
    # Case-SENSITIVE on purpose (-cnotmatch): see note in the package copy -
    # Turkish/Azerbaijani Windows break [A-Za-z] on "I" under -notmatch.
    if ($t -cnotmatch '^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
        Write-Warning "user.env: not a NAME=value line: $line"; continue
    }
    $name = $Matches[1]; $value = $Matches[2].Trim()
    if ($value -match '^"(.*)"$' -or $value -match "^'(.*)'$") { $value = $Matches[1] }
    if ($value) { Set-Item -LiteralPath "env:$name" -Value $value; $applied++ }
    elseif (Test-Path -LiteralPath "env:$name") { Remove-Item -LiteralPath "env:$name" }
}

# --- Frame log (only with -Measure) ---
if ($Measure) {
    $env:LARP_FRAME_LOG = Join-Path $logs ("frames-" + (Get-Date -Format 'yyyyMMdd-HHmmss') + ".csv")
    Write-Host "Frame log: $env:LARP_FRAME_LOG"
}

# --- Title start command line ---
# The title path is quoted: unquoted, Start-Process splits it at spaces.
$argv = @('run', "`"$title`"", '--execute')
if ($opt['stream_budget'] -ne 'default') { $argv += @('--stream-budget', $opt['stream_budget']) }
$argv += '--'; $argv += '-skipToIIS'
if ($Extra) { $argv += $Extra.Split(' ') }

Write-Host 'larp-Zer0-AMD (AMD branch: FSR + XeSS)'
Write-Host ("Package:  {0}" -f $pkg)
Write-Host ("Program:  {0}" -f (Split-Path -Leaf $larp))
Write-Host ("Title:    {0}" -f $title)
Write-Host ("Data:     {0}" -f $data)
Write-Host ("Cache:    {0}" -f $cache)
Write-Host ("Switches: {0} from config\user.env" -f $applied)

# Display: the environment wins, otherwise the value comes from the laid-out settings.ini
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
Write-Host ("Cap {0} fps | FG {1} ({2}) | Upscaler {3} | Frame log {4}" -f `
    $env:LARP_FRAME_RATE, $shownFg, $shownGen, $shownUp, `
    $(if ($env:LARP_FRAME_LOG) { 'on' } else { 'off' }))

if ($Check) {
    Write-Host ''
    Write-Host 'Paths (no game start, -Check):'
    Write-Host ("  {0,-24} {1}" -f 'Game',         $gameDir)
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
    Write-Host 'Resolved LARP_* variables (no game start, -Check):'
    Get-ChildItem env:LARP_* | Sort-Object Name | ForEach-Object {
        Write-Host ("  {0,-32} {1}" -f $_.Name, $_.Value)
    }
    Write-Host ''
    Write-Host 'Command line (no game start, -Check):'
    Write-Host ("  {0} {1}" -f (Split-Path -Leaf $larp), ($argv -join ' '))
    exit 0
}

# --- Prevent a double start: two instances share logs, cache and data ---
$running = @(Get-Process -Name 'larp' -ErrorAction SilentlyContinue)
if ($running.Count -gt 0 -and -not $Force) {
    Stop-With ("larp is already running (PID {0})." -f $running[0].Id) 'Start it again only with -Force.' 4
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
Write-Host ("Exit {0}  (log: {1})" -f $p.ExitCode, (Join-Path $logs 'play.log'))
exit $p.ExitCode
