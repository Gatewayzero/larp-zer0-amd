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
    [string]$Extra = '',
    # The package folder. start.cmd passes it, because the launcher may run from
    # a decoded copy outside the package (start.ps1.b64); unset, this file's own
    # folder is the package.
    [string]$Package = ''
)

$ErrorActionPreference = 'Stop'

$pkg  = if ($Package) { (Resolve-Path -LiteralPath $Package).ProviderPath.TrimEnd('\') } else { $PSScriptRoot }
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
$opt = @{ frame_rate = '30'; stream_budget = 'default'; fsr_fg_version = 'default'; hdr = 'off'; controls = 'sas' }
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
if ($opt['frame_rate'] -notin '30', '40', '60', '120', '240') {
    Stop-With "options.ini: frame_rate is 30, 40, 60, 120 or 240, not $($opt['frame_rate'])" 'Fix config\options.ini.' 3
}
if ($opt['stream_budget'] -notmatch '^(default|[1-9][0-9]{0,6})$') {
    Stop-With "options.ini: stream_budget is default or a MB number, not $($opt['stream_budget'])" 'Fix config\options.ini.' 3
}
if ($opt['fsr_fg_version'] -notmatch '^(default|[0-9]+(\.[0-9]+){0,2})$') {
    Stop-With "options.ini: fsr_fg_version is default or a version, not $($opt['fsr_fg_version'])" 'Fix config\options.ini.' 3
}
if ($opt['hdr'] -notin 'off', 'on') {
    Stop-With "options.ini: hdr is off or on, not $($opt['hdr'])" 'Fix config\options.ini.' 3
}
if ($opt['controls'] -notin 'sas', 'mnk', 'off') {
    Stop-With "options.ini: controls is sas, mnk or off, not $($opt['controls'])" 'Fix config\options.ini.' 3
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
# NVIDIA's files are not part of this package: the folder is where a player
# puts _nvngx.dll and nvngx_dlssg.dll from a DLSS 3 game or NVIDIA's DLSS SDK.
# No DLSS on an AMD card: the layer then only notes that no NGX core was found.
$env:LARP_DLSS_PATH      = Join-Path $bin 'dlss'
$env:LARP_SHADER_REPLACE = Join-Path $bin 'shader-replace'
# NVIDIA's DLSS models live in bin\dlss; start.cmd sets LARP_DLSS_PATH to that
# folder, in batch, so the models are found whether or not this script runs
# (an antivirus program removes .ps1 files from downloaded archives). Read here
# for the warning and the -Check line only - nothing is set.
$dlssDir = Join-Path $bin 'dlss'
$dlssG   = Join-Path $dlssDir 'nvngx_dlssg.dll'
$env:LARP_FRAME_RATE     = $opt['frame_rate']
if ($opt['fsr_fg_version'] -ne 'default') { $env:LARP_FSR_FG_VERSION = $opt['fsr_fg_version'] }
# HDR10 output. The layer reads this from the environment only (`hdr_enabled()`
# in crates/larp-gpu/src/hdr.rs); it has no settings.ini key and no F10 row.
# It needs Windows in HDR mode for the display, else the layer logs
# "Windows display is not in HDR mode; falling back to SDR" and stays SDR.
if ($opt['hdr'] -eq 'on') { $env:LARP_HDR = '1' } else { Remove-Item -LiteralPath env:LARP_HDR -ErrorAction SilentlyContinue }
# Mouse and keyboard. Two implementations ship in this binary: SAS's own
# (`gameinput/sas.rs`: on unless SAS_KBM=0 or controls.ini says enabled=false)
# and the layer's own (the F10 "controls" row, `mouse.rs`: LARP_CONTROLS=mnk).
# `mouse::mnk_enabled()` returns false while SAS's is on - that is why the F10
# row switches itself back to off. SAS_KBM=0 stands SAS's input down and hands
# the keys and the mouse to the layer.
switch ($opt['controls']) {
    'mnk' {
        $env:SAS_KBM = '0'
        $env:LARP_CONTROLS = 'mnk'
    }
    'off' {
        $env:SAS_KBM = '0'
        $env:LARP_CONTROLS = 'pad'
    }
    default {
        Remove-Item -LiteralPath env:SAS_KBM -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath env:LARP_CONTROLS -ErrorAction SilentlyContinue
    }
}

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
# The file is read as bytes and decoded by its mark: an editor on Windows saves
# "Unicode" (UTF-16) or UTF-8 with a mark, and a switch file read in the wrong
# encoding silently loses every line below. Without a mark it is UTF-8 when it
# decodes cleanly and the system's own encoding otherwise.
$bytes = [System.IO.File]::ReadAllBytes($cfg)
if ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) {
    $text = [System.Text.Encoding]::Unicode.GetString($bytes, 2, $bytes.Length - 2)
} elseif ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF) {
    $text = [System.Text.Encoding]::BigEndianUnicode.GetString($bytes, 2, $bytes.Length - 2)
} elseif ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
    $text = [System.Text.Encoding]::UTF8.GetString($bytes, 3, $bytes.Length - 3)
} else {
    # A UTF-16 file a text editor wrote without its mark: every other byte is
    # zero, which reads as invisible characters between the letters and made
    # every line "not a NAME=value line". The zeros place it.
    $probe = [Math]::Min($bytes.Length, 256)
    $half = [Math]::Floor($probe / 2)
    $oddZeros = 0; $evenZeros = 0
    for ($i = 0; $i -lt $probe; $i++) {
        if ($bytes[$i] -ne 0) { continue }
        if ($i % 2) { $oddZeros++ } else { $evenZeros++ }
    }
    if ($half -ge 2 -and $oddZeros -ge [Math]::Floor($half / 2) -and $evenZeros -lt [Math]::Floor($half / 2)) {
        $text = [System.Text.Encoding]::Unicode.GetString($bytes)
    } elseif ($half -ge 2 -and $evenZeros -ge [Math]::Floor($half / 2) -and $oddZeros -lt [Math]::Floor($half / 2)) {
        $text = [System.Text.Encoding]::BigEndianUnicode.GetString($bytes)
    } else {
        $asUtf8 = [System.Text.Encoding]::UTF8.GetString($bytes)
        $text = if ($asUtf8.Contains([string][char]0xFFFD)) { [System.Text.Encoding]::Default.GetString($bytes) } else { $asUtf8 }
    }
}
# Marks a copy from a document or a chat window adds are invisible and break the
# match, so they are dropped before the line is read; a line that still fails
# names the characters it carries, so the next report can be acted on.
foreach ($line in ($text -split '\r\n|\r|\n')) {
    $line = $line -replace '[\uFEFF\u200B\u200C\u200D\u2060\u00A0\u00AD]', ''
    $t = $line.Trim()
    if (-not $t -or $t -match '^[#;]') { continue }
    # Case-SENSITIVE on purpose (-cnotmatch): with -notmatch the engine folds
    # case with the current culture, and on a Turkish or Azerbaijani Windows the
    # letter "I" no longer matches [A-Za-z] - a clean line such as
    # LARP_DISPLAY_MODE=borderless is then warned away and never applied.
    # The class already covers both cases, so nothing is lost.
    if ($t -cnotmatch '^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
        $odd = @($line.ToCharArray() | Where-Object { [int]$_ -lt 32 -or [int]$_ -gt 126 } |
                 Select-Object -First 4 | ForEach-Object { 'U+{0:X4}' -f [int]$_ }) -join ' '
        if ($odd) { Write-Warning "user.env: not a NAME=value line (carries $odd): $line" }
        else { Write-Warning "user.env: not a NAME=value line: $line  (expected NAME=value, one switch a line, no 'set', no '`$env:')" }
        continue
    }
    $name = $Matches[1]; $value = $Matches[2].Trim()
    if ($value -match '^"(.*)"$' -or $value -match "^'(.*)'$") { $value = $Matches[1] }
    if ($value) { Set-Item -LiteralPath "env:$name" -Value $value; $applied++ }
    elseif (Test-Path -LiteralPath "env:$name") { Remove-Item -LiteralPath "env:$name" }
}

# --- Small-card defaults: dedicated VRAM below 10 GB ---
# Win32_VideoController.AdapterRAM is a 32-bit field and reports nonsense above
# 4 GB, so the dedicated VRAM is read from the display class key instead:
# HardwareInformation.qwMemorySize, REG_QWORD, bytes.
$vramLimitBytes = [uint64]16 * 1GB   # cards below this run as a Series S
$tinyLimitBytes  = [uint64]9  * 1GB   # 8 GB class: the console's budget is still too much

function Get-GpuVramInfo {
    param(
        [string]$ClassKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}',
        [int]$MaxIndex = 3
    )
    $adapters = @()
    for ($i = 0; $i -le $MaxIndex; $i++) {
        $key = Join-Path $ClassKey ('{0:D4}' -f $i)
        if (-not (Test-Path -LiteralPath $key)) { continue }
        try { $props = Get-ItemProperty -LiteralPath $key -ErrorAction Stop } catch { continue }
        $rawSize = $props.'HardwareInformation.qwMemorySize'
        if ($null -eq $rawSize) { continue }
        $bytes = [uint64]0
        if (-not [uint64]::TryParse([string]$rawSize, [ref]$bytes)) { continue }
        if ($bytes -eq 0) { continue }
        $adapters += [pscustomobject]@{ Bytes = $bytes; Name = [string]$props.DriverDesc }
    }
    # The card that draws is the one with a current mode; using its own entry
    # keeps a second adapter from masking a small card. Fallback: the largest.
    $active = ''
    try {
        $cim = @(Get-CimInstance -ClassName Win32_VideoController -ErrorAction Stop)
        $withMode = @($cim | Where-Object { $_.CurrentHorizontalResolution })
        if ($withMode.Count -gt 0) { $active = [string]$withMode[0].Name }
        elseif ($cim.Count -gt 0)   { $active = [string]$cim[0].Name }
    } catch { }
    $pick = $null
    if ($active -and $adapters.Count -gt 0) {
        $pick = $adapters | Where-Object { $_.Name -eq $active } | Select-Object -First 1
    }
    if (-not $pick -and $adapters.Count -gt 0) {
        $pick = $adapters | Sort-Object Bytes -Descending | Select-Object -First 1
    }
    if (-not $pick) { return [pscustomobject]@{ Bytes = [uint64]0; Name = '' } }
    $name = if ($pick.Name) { $pick.Name } elseif ($active) { $active } else { 'GPU' }
    return [pscustomobject]@{ Bytes = [uint64]$pick.Bytes; Name = $name }
}

function Get-SmallCardDefaults {
    param(
        [uint64]$VramBytes,
        [uint64]$LimitBytes = 16GB,
        [uint64]$LimitTiny = 9GB,
        [bool]$BudgetIsDefault = $true,
        [bool]$Rdna2 = $false,
        [string]$GpuName = 'GPU'
    )
    if ($VramBytes -eq 0) {
        return 'GPU: dedicated VRAM could not be read - small-card defaults not applied, config\user.env stays as shipped.'
    }
    if ($VramBytes -ge $LimitBytes) { return '' }
    # (16 GB: from there the Series X budget fits beside the layer's copies.)
    $vramMb = [math]::Round($VramBytes / 1MB)
    $applied = @()
    # The console model decides the title's memory model and its render
    # target: Series X streams 6236 MB of textures and draws 3840x2160, which
    # on a card of 8 GB fills the card's own budget and goes past it with the
    # layer's copies (a report showed 8321 MB used against a 6441 MB budget,
    # ended by the driver with a removed device, 0x887A0006). Series S is the
    # model for this size of memory: 3977 MB streamed and 1920x1080 drawn.
    # Below 16 GB of dedicated VRAM the larger model is not safe: the layer's
    # own copies (back buffers, depth, motion vectors, kept mips) sit next to
    # the title's 6236 MB, so cards of 10, 12 and 16 GB carry the same risk
    # as an 8 GB card does. 16 GB is where Series X fits again.
    # A run without this package's start script reaches it with
    # `--console series-s` as well, and -Extra passes it through if wanted.
    if (-not $script:sawConsoleArg) {
        $script:consoleArg = 'series-s'
        $applied += 'Series S console profile'
    }
    # An explicit value (config\user.env or the calling shell) always wins.
    if (-not $env:LARP_DYNAMIC_VRAM) { $env:LARP_DYNAMIC_VRAM = '1';    $applied += 'dynamic VRAM governor' }
    if ($VramBytes -ge $LimitTiny) {
        # 10..16 GB: the Series S model leaves room; more kept mips spare reloading.
        if (-not $env:LARP_KEPT_MIPS_MB) { $env:LARP_KEPT_MIPS_MB = '1024'; $applied += '1024 MB kept mips' }
    }
    else {
        # 8 GB and below: the layer's own cap (512 MB) stays. On this size every
        # megabyte of kept mips is one the textures cannot stream into. Series S
        # streams 3977 MB, and that was still too much beside the layer's copies
        # in two reports (an RX 6600 and an RTX 4060, both 8 GB). The title drops
        # texture levels to fit --stream-budget (it lowers only), which costs
        # detail at distance instead of a removed device.
        # The card's own budget, 1 GB below what it has: Windows and the desktop
        # keep their share, and the layer plans against the rest instead of
        # against what DXGI reports as the whole card. A report on an RX 6600
        # (8 GB) sat at 7+ GB used with 3 GB of textures, 2.2 GB of it named by
        # no pool - the title's own memory and the driver's, which no switch of
        # ours reaches.
        # 6 GB in all is the ceiling on this class of card: of the 8 GB the
        # desktop, the title's own memory and the driver's take their share, and
        # the layer has to stay below the rest. Below 7 GB of dedicated VRAM the
        # card's own size minus 1 GB is the lower of the two.
        # RDNA2 is held to 5 GB in all: its driver and the title keep more of the
        # 8 GB to themselves (a reported RX 6600 showed 2.2 GB that no pool of
        # the layer named), so the layer plans against 5120 MB there and against
        # 6144 MB elsewhere - a report on an RTX 4060 was settled at 6 GB.
        $capMb = if ($Rdna2) { 5120 } else { 6144 }
        $cardBudgetMb = [int][math]::Min($capMb, [math]::Max(4096, [math]::Round($VramBytes / 1MB) - 1000))
        if (-not $script:sawCardBudget) {
            $script:cardBudgetArg = [string]$cardBudgetMb
            $applied += ('{0} MB card budget' -f $cardBudgetMb)
        }
        if (-not $script:sawStreamArg -and $BudgetIsDefault) {
            $script:streamArg = '2560'
            $applied += '2560 MB stream budget'
        }
        # One level off the streamed textures is the largest saving that does not
        # cost resolution: the layer asks for textures one mip coarser at every
        # distance, about three quarters off the nearest ones (cardmem.rs,
        # ask_texture_drop). Two is there for a card of 6 GB or a shared one.
        if (-not $env:LARP_TEXTURE_DETAIL) {
            # Two levels down where the card budget is under 7.5 GB (8 GB and
            # below): one level was not enough on the reported 8 GB card.
            $env:LARP_TEXTURE_DETAIL = if ($cardBudgetMb -lt 7500) { '2' } else { '1' }
            $applied += ('texture detail {0} levels down' -f $env:LARP_TEXTURE_DETAIL)
        }
        $applied += 'layer default 512 MB kept mips'
    }
    if ($applied.Count -eq 0) {
        return ('GPU: {0}, {1} MB VRAM - small card, but the memory switches are already set explicitly; nothing changed.' -f $GpuName, $vramMb)
    }
    return ('GPU: {0}, {1} MB VRAM - small-card defaults on ({2}).' -f $GpuName, $vramMb, ($applied -join ', '))
}

# Runs after config\user.env, so an explicit value there is never overwritten.
# Resolution, upscaler and frame generation are not touched: those are the
# user's choices in the F10 menu.
$script:consoleArg = ''
$script:cardBudgetArg = ''
$script:sawConsoleArg = ($Extra -match '--console')
$script:sawStreamArg  = ($Extra -match '--stream-budget')
$script:sawCardBudget = ($Extra -match '--card-budget')
$script:streamArg     = ''
$gpu = Get-GpuVramInfo

# --- RDNA2 (RX 6000): every pixel program leaves at the kill -------------------
# On RDNA2 the driver hangs on the "live quads" form of a pixel shader (a discard
# followed by an early quad ret). The layer's default covers three program hashes
# (larp-shader emit/mod.rs, DEFAULT_NO_LIVE_QUADS); a report on an RX 6600 that
# kept hanging was fixed by `all`, i.e. every pixel program in the fallback form.
# Set here rather than in config\user.env, because an update of the package
# replaces that file and the line would be gone again. An explicit value in
# user.env still wins (it is read before this block), and cards of other
# generations never see it: RDNA3/4 and NVIDIA/Intel are untouched.
$rdna2 = ($gpu.Name -match '(?i)(RX\s*6[0-9]{3}|Radeon\s+RX\s*6)')
$noLiveQuadsNote = ''
if ($rdna2 -and -not $env:LARP_NO_LIVE_QUADS) {
    $env:LARP_NO_LIVE_QUADS = 'all'
    $noLiveQuadsNote = 'LARP_NO_LIVE_QUADS=all (RDNA2: the driver hangs on the live-quad form)'
}

$gpuNote = Get-SmallCardDefaults -VramBytes $gpu.Bytes -LimitBytes $vramLimitBytes -LimitTiny $tinyLimitBytes `
                                 -BudgetIsDefault ($opt['stream_budget'] -eq 'default') -Rdna2 $rdna2 -GpuName $gpu.Name

# --- Frame log (only with -Measure) ---
if ($Measure) {
    $env:LARP_FRAME_LOG = Join-Path $logs ("frames-" + (Get-Date -Format 'yyyyMMdd-HHmmss') + ".csv")
    Write-Host "Frame log: $env:LARP_FRAME_LOG"
}

# --- Title start command line ---
# The title path is quoted: unquoted, Start-Process splits it at spaces.
$argv = @('run', "`"$title`"", '--execute')
if ($script:consoleArg)    { $argv += @('--console', $script:consoleArg) }
if ($script:cardBudgetArg) { $argv += @('--card-budget', $script:cardBudgetArg) }
if ($opt['stream_budget'] -ne 'default') { $argv += @('--stream-budget', $opt['stream_budget']) }
elseif ($script:streamArg)                { $argv += @('--stream-budget', $script:streamArg) }
$argv += '--'; $argv += '-skipToIIS'
if ($Extra) { $argv += $Extra.Split(' ') }

Write-Host 'larp-Zer0-AMD (AMD branch: FSR + XeSS)'
Write-Host ("Package:  {0}" -f $pkg)
Write-Host ("Program:  {0}" -f (Split-Path -Leaf $larp))
Write-Host ("Title:    {0}" -f $title)
Write-Host ("Data:     {0}" -f $data)
Write-Host ("Cache:    {0}" -f $cache)
Write-Host ("Switches: {0} from config\user.env" -f $applied)
if ($gpuNote) { Write-Host $gpuNote }
if ($noLiveQuadsNote) { Write-Host ("GPU:  {0}" -f $noLiveQuadsNote) }
if ($gpu.Bytes -gt 0 -and $gpu.Bytes -lt $vramLimitBytes) {
    Write-Host 'Note: Intel''s XeSS frame generation keeps depth and motion copies in the card''s memory.'
    Write-Host '      If the VRAM row of the F9 panel stays at its budget, set Frame generator to fsr.'
}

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
# Frame Generation set to dlss without the models ends as "frame generation off"
# in play.log; say it here, where it can still be changed.
if ("$shownGen".Trim().ToLowerInvariant() -eq 'dlss' -and -not (Test-Path -LiteralPath $dlssG)) {
    Write-Warning "Frame Generation is set to dlss, but bin\dlss\nvngx_dlssg.dll is missing - this package ships no NVIDIA DLSS models. Put nvngx_dlss.dll (Super Resolution) and nvngx_dlssg.dll (Frame Generation) into bin\dlss, or set fsr in the F10 menu."
}
Write-Host ("Cap {0} fps | FG {1} ({2}) | Upscaler {3} | HDR {4} | Controls {5} | Frame log {6}" -f `
    $env:LARP_FRAME_RATE, $shownFg, $shownGen, $shownUp, `
    $(if ($env:LARP_HDR -eq '1') { 'on' } else { 'off' }), `
    $(if ($env:SAS_KBM -eq '0') { if ($env:LARP_CONTROLS -eq 'pad') { 'pad only' } else { 'layer mouse+keys' } } else { 'sas' }), `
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
    $dlssText = if (Test-Path -LiteralPath (Join-Path $dlssDir 'nvngx_dlss.dll')) { $dlssDir }
                else { 'none (bin\dlss holds no nvngx_dlss.dll)' }
    Write-Host ("  {0,-24} {1}" -f 'dlss',         $dlssText)
    Write-Host ("  {0,-24} {1}" -f 'shader',       $env:LARP_SHADER_REPLACE)
    $gpuText = if ($gpu.Bytes) { '{0} MB VRAM ({1})' -f [math]::Round($gpu.Bytes / 1MB), $gpu.Name }
               else { 'unknown (HardwareInformation.qwMemorySize not readable)' }
    Write-Host ("  {0,-24} {1}" -f 'GPU',          $gpuText)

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
# play.log is truncated by Start-Process on launch, so the line is appended
# after the run instead of before it.
if ($gpuNote) { Add-Content -LiteralPath (Join-Path $logs 'play.log') -Value $gpuNote }
Write-Host ("Exit {0}  (log: {1})" -f $p.ExitCode, (Join-Path $logs 'play.log'))
exit $p.ExitCode
