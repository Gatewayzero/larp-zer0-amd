# larp-Zer0-AMD - configure.ps1
#
# Trägt einmalig den Spieleordner ein und schreibt game-dir.txt in den
# Paketordner. Danach findet start.ps1 das Spiel ohne weitere Angaben.
#
# Aufruf ohne Argument: fragt interaktiv nach dem Pfad.
# Aufruf mit Argument:  powershell -NoProfile -File bin\configure.ps1 -GameDir "D:\Spiele\..."
#
# Exit-Codes: 0 = eingetragen, 1 = Pfad unbrauchbar, 2 = nichts eingegeben.

param(
    [string]$GameDir = ''
)

$ErrorActionPreference = 'Stop'

function Fail([string]$message, [int]$code = 1) {
    Write-Host ''
    Write-Host "FEHLER: $message" -ForegroundColor Red
    Write-Host ''
    exit $code
}

$here = $PSScriptRoot
$pkg  = Split-Path -Parent $here

Write-Host 'larp-Zer0-AMD - Einrichtung'
Write-Host ("Paketordner: {0}" -f $pkg)
Write-Host ''

if (-not $GameDir) {
    Write-Host 'Ordner des Spiels angeben, also den Ordner, in dem game_scarlett_master.exe liegt.'
    Write-Host 'Im Explorer in den Ordner gehen, den Pfad aus der Adresszeile kopieren und hier einfügen.'
    Write-Host 'Mit Enter ohne Eingabe abbrechen.'
    Write-Host ''
    $GameDir = Read-Host 'Spieleordner'
    if (-not $GameDir) { Fail 'kein Pfad eingegeben. Es wurde nichts geändert.' 2 }
}

# Anführungszeichen, Leerzeichen und Umgebungsvariablen bereinigen
$path = $GameDir.Trim().Trim('"').Trim("'").Trim()
if (-not $path) { Fail 'leerer Pfad. Es wurde nichts geändert.' 2 }

$path = [Environment]::ExpandEnvironmentVariables($path)
if ($path -eq '~') {
    $path = $env:USERPROFILE
} elseif ($path.StartsWith('~\') -or $path.StartsWith('~/')) {
    $path = Join-Path $env:USERPROFILE $path.Substring(2)
}

# Wurde die exe selbst angegeben, den Ordner davon nehmen
if ($path -match '(?i)\.exe$') { $path = Split-Path -Parent $path }

if (-not $path) { Fail 'Pfad zeigt auf kein Verzeichnis.' 2 }
if (-not (Test-Path -LiteralPath $path -PathType Container)) {
    Fail ("Ordner nicht gefunden:`n  {0}`nBitte Laufwerksbuchstaben und Schreibweise prüfen." -f $path)
}

$resolved = (Resolve-Path -LiteralPath $path).ProviderPath.TrimEnd('\')
$title = Join-Path $resolved 'game_scarlett_master.exe'

if (-not (Test-Path -LiteralPath $title -PathType Leaf)) {
    Write-Host ''
    Write-Host ("In diesem Ordner liegt keine game_scarlett_master.exe:`n  {0}" -f $resolved) -ForegroundColor Yellow

    # Eine Ebene tiefer nachsehen und Hinweise geben, statt nur abzulehnen
    $near = @()
    try {
        $near = @(Get-ChildItem -LiteralPath $resolved -Directory -ErrorAction SilentlyContinue |
            Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'game_scarlett_master.exe') } |
            Select-Object -First 5)
    } catch { }

    if ($near.Count -gt 0) {
        Write-Host ''
        Write-Host 'Eine Ebene tiefer gefunden - diesen Pfad eintragen:' -ForegroundColor Yellow
        $near | ForEach-Object { Write-Host ("  {0}" -f $_.FullName) }
    } else {
        Write-Host ''
        Write-Host 'Gesucht wird genau diese Datei; sie liegt im Spieleordner direkt auf oberster Ebene.'
        Write-Host 'Beispiel für den Aufruf mit Pfad:'
        Write-Host '  configure.cmd -GameDir "D:\Spiele\GTA6"'
    }
    Fail 'game_scarlett_master.exe nicht gefunden. Es wurde nichts geändert.' 1
}

# game-dir.txt: UTF-8 ohne BOM, eine Zeile, CRLF (start.ps1 trimmt beides)
$target = Join-Path $pkg 'game-dir.txt'
$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($target, $resolved + [Environment]::NewLine, $utf8)

# Zurücklesen und belegen, dass der Pfad angekommen ist
$check = ''
if (Test-Path -LiteralPath $target) {
    $check = (Get-Content -LiteralPath $target -TotalCount 1)
    if ($check) { $check = $check.Trim().TrimStart([char]0xFEFF) }
}
if ($check -ne $resolved) {
    Fail ("game-dir.txt konnte nicht geschrieben werden:`n  {0}`nLiegt der Paketordner auf einem schreibgeschützten Laufwerk?" -f $target)
}

Write-Host ''
Write-Host 'Eingetragen.' -ForegroundColor Green
Write-Host ("  Spieleordner: {0}" -f $resolved)
Write-Host ("  Titel:        {0}" -f $title)
Write-Host ("  Datei:        {0}" -f $target)
Write-Host ''
Write-Host 'Nächster Schritt: start.cmd doppelklicken.'
Write-Host 'Im Spiel zeigt F10 die Bild-Einstellungen (Upscaler, Frame Generation, Bildrate).'
exit 0
