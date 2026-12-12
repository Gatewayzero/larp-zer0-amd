# larp-Zer0-AMD — Download und Release-Text

Diese Datei ist die Vorlage für die Release-Beschreibung auf GitLab. Die Werte in
spitzen Klammern werden beim Upload eingesetzt.

## Download

ZIP: <wird nach dem Upload eingesetzt>

SHA-256 (ZIP): steht neben der Datei in `larp-Zer0-AMD.zip.sha256` und auf der Release-Seite. Ein ZIP kann seinen eigenen Hash nicht enthalten — dort muesste er nach dem Packen hineingeschrieben werden, was den Hash wieder aendern wuerde.

Größe entpackt: 205 MB (183 Dateien) · Lizenz: GPL-3.0-or-later · Stand: 12.12.2026

> Der Wert oben ist der Hash der zuletzt gebauten ZIP-Datei. Ein ZIP kann seinen
> eigenen Hash nicht enthalten — sobald diese Zeile gesetzt ist, wird das ZIP
> erneut gebaut und hat einen anderen Hash. Verbindlich sind der Wert auf der
> Release-Seite und die Datei `larp-Zer0-AMD.zip.sha256` neben dem ZIP.

## Quellcode

Repository: <https://gitlab.com/gateway-zer0-group/larp-zer0-amd>
Projekt-ID 90222938 · Gruppe `gateway-zer0-group` · Zweig `main`

Ausgangsstand des Binaries ist `larp-amd-enhanced`, Commit `eedc6c3`. Alle
Änderungen daran sind im Repository als Commit bzw. Patch nachvollziehbar — auch
die 238 ersetzten Bytes in den eingebetteten Pfad-Strings (siehe `NOTICE.md`).

## Was das ist

Startpaket für den **larp**-Translationslayer, der ein Xbox-Series-Spiel unter
Windows nativ startet. AMD-Zweig: FidelityFX Super Resolution plus XeSS-Frame-
Generation, gemessen auf einer Radeon RX 7900 XT.

Enthalten: Layer (`bin\larp.exe`), DirectX-12-Agility-SDK, FSR- und XeSS-Laufzeit,
158 Ersatzshader, Konfiguration, Startskripte, Setup-Assistent.

**Nicht** enthalten: Spieldateien, Spielstände, Logs, Menyoo oder andere Mods.
Eine eigene, rechtmäßige Kopie des Spiels ist Voraussetzung.

## Installation in drei Schritten

1. ZIP entpacken (nicht nach `C:\Program Files`, nicht in einen OneDrive-Ordner).
2. `setup.cmd` doppelklicken, Spieleordner wählen (der Ordner mit
   `game_scarlett_master.exe`). Der Assistent prüft Windows, Paketdateien und
   Spieleordner und macht einen Preflight, der nichts startet.
3. `start.cmd` doppelklicken. Der erste Start dauert länger (Shader-Übersetzung).
   Im Spiel zeigt `F10` das Bild-Menü. `start.cmd -Measure` schreibt ein Frame-Log.

Details, Fehlertabelle und Windows-Grafikeinstellungen: `SETUP.md`.
Vorgaben: 30 fps, FSR Performance, 2× Frame Generation über XeSS.

## Voraussetzungen

- Windows 10 oder 11, 64 Bit
- CPU mit AVX2 (Intel Haswell / AMD Zen 1 oder neuer)
- AMD RDNA2/3/4 empfohlen (16 GB VRAM), NVIDIA läuft, ist aber nicht der Zielpfad
- 205 MB für das Paket, 10 GB frei für den Shader-Cache beim ersten Start
- Aktueller Grafiktreiber

## Prüfsummen

Alle Dateien einzeln: `SHA256SUMS.txt` im Paket, prüfen mit

```
sha256sum -c SHA256SUMS.txt
```

## Keine Verbindung zum Spielehersteller

Dieses Paket steht in keiner Verbindung zum Hersteller oder Publisher des Spiels
und wird von ihm weder unterstützt noch gebilligt. Marken- und Produktnamen gehören
ihren jeweiligen Inhabern. Lizenz und Herkunft: `NOTICE.md`.
