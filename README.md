# larp-Zer0-AMD

Ein verteilbares Startpaket für den **larp**-Translationslayer, der ein Xbox-Series-Spiel
unter Windows nativ startet. Dies ist der **AMD-Zweig**: FidelityFX Super Resolution (FSR)
plus XeSS-Frame-Generation, gebaut und gemessen auf einer Radeon RX 7900 XT.
Auf NVIDIA-Karten läuft das Paket auch (dann im F10-Menü auf DLSS stellen), Zielpfad sind
aber RDNA2/3/4.

Das Paket enthält **keine Spieldateien**. Es bringt nur den Layer, seine DLLs, einen
Satz Ersatzshader und eine Konfiguration mit. Du zeigst einmal auf deinen eigenen
Spieleordner, danach startet `start.cmd` das Spiel.

---

## Was hier NICHT drin ist

| Fehlt absichtlich | Warum |
|---|---|
| Spieldateien (`game_scarlett_master.exe` und alles daneben) | Du hast das Spiel selbst; weitergegeben wird hier nichts davon. |
| Spielstände, Profile | Sind persönlich und gehören nicht in ein fremdes Paket. |
| Mods (Menyoo & Co.) | Fremde Inhalte, Weiterverteilung ungeklärt. Link zum Selbstholen: `mods\README.md`. |
| Mess-Logs des Ursprungs-Builds | Enthalten Messreihen und lokale Pfade. Neue Logs entstehen in `logs\`. |

Das Paket schreibt ausschließlich in seinen eigenen Ordner (`data\`, `cache\`, `logs\`).
Der Spieleordner bleibt unverändert.

---

## Voraussetzungen

- Windows 10 oder 11, x64
- CPU mit **AVX2** (Intel Haswell/AMD Zen 1 oder neuer)
- GPU: **AMD RDNA2/3/4** (RX 6000/7000/9000) – NVIDIA funktioniert, ist aber nicht der Zielpfad
- **16 GB VRAM empfohlen**, 12 GB gehen mit kleineren Texturdistanzen, 8 GB nur mit
  `stream_budget` in `config\options.ini`
- Ein eigener, rechtmäßiger Spieleordner mit `game_scarlett_master.exe`
- ca. 205 MB für das Paket, plus **10 GB frei** für Shader-/Pipeline-Cache beim ersten Start
- Treiber aktuell (AMD Adrenalin; FSR-Frame-Generation braucht einen Treiber, der sie anbietet)

---

## Installation in 4 Schritten

Der kürzeste Weg ist **`setup.cmd` doppelklicken**: der Assistent prüft Windows und
die Paketdateien, fragt nach dem Spieleordner, macht den Preflight und legt auf
Wunsch eine Desktop-Verknüpfung an (`-Shortcut`). Eine Seite für Einsteiger mit
Fehlertabelle: `SETUP.md`. Die Schritte unten sind derselbe Ablauf von Hand.

1. **Entpacken.** ZIP in einen Ordner mit Schreibrechten entpacken, z. B.
   `D:\Spiele\larp-Zer0-AMD`. Nicht unter `C:\Program Files` und nicht in einen
   OneDrive-synchronisierten Ordner – der Layer schreibt dort in `cache\` und `data\`.
2. **`configure.cmd` doppelklicken.** Es fragt nach dem Spieleordner (der Ordner, in dem
   `game_scarlett_master.exe` liegt) und schreibt `game-dir.txt` daneben. Ohne Nachfrage:
   `configure.cmd -GameDir "D:\Spiele\DeinSpiel"`. `setup.cmd` erledigt denselben
   Schritt mit zusätzlichen Prüfungen.
3. **`start.cmd` doppelklicken.** Das Spiel startet. Beim ersten Start werden
   `data\7952987A\settings.ini` und der Cache angelegt; der erste Start dauert dadurch
   länger (Shader-Übersetzung).
4. **Im Spiel `F10` drücken.** Das Menü zeigt Bildrate, Upscaler, Frame Generation und
   die Qualitätsstufen. Änderungen wirken sofort und werden in
   `data\7952987A\settings.ini` gespeichert.

Vorher prüfen, ohne das Spiel zu starten:

```
start.cmd -Check
```

Das zeigt Spieleordner, Daten-/Cache-Pfade, alle `LARP_*`-Variablen und die
Kommandozeile, mit der der Titel gestartet würde. Exit-Code 0 = alles aufgelöst.

---

## Vorgaben des Pakets

| Einstellung | Wert | Wo |
|---|---|---|
| Bildrate | 30 fps (Xbox-Wert) | `config\options.ini`, `config\settings.ini` |
| Upscaler | FSR, Modus Performance (intern 1920×1080 bei 4K) | `config\settings.ini` |
| Frame Generation | 2× über **XeSS** (30 → 60 gezeigte Bilder) | `config\settings.ini` |
| Fenstermodus | Borderless (kein Moduswechsel bei Alt-Tab) | `config\user.env` |
| Pacing | `LARP_EVEN_PACING=1`, PSO-Warten auf 4 ms gekappt | `config\user.env` |

Alle vier Bildschalter sind im F10-Menü änderbar; das Paket erzwingt sie nicht über
Umgebungsvariablen. Wer die Vorgaben zurücksetzen will, löscht
`data\7952987A\settings.ini` und startet neu.

Feintuning für andere Hardware steht auskommentiert in `config\user.env`
(Thread-Anzahl, gehaltene Mips) und `config\options.ini` (`stream_budget` für volllaufenden
VRAM). Jede Zeile dort ist kommentiert.

---

## Logs und Messungen

- `logs\play.log` – Standardausgabe und Fehlerausgabe des Layers, pro Start überschrieben.
  Hier steht auch, ob FSR, FSR-Frame-Generation und die Ersatzshader geladen wurden.
  Zeilen wie `unknown key ... ignored` sind erwartet: das mitgelieferte Binary kennt
  einen Teil der Schlüssel aus `settings.ini` nicht.
- `logs\frames-<Datum>-<Zeit>.csv` – nur mit `-Measure`.

Messlauf:

```
start.cmd -Measure
```

Das schreibt pro Titel-Frame eine Zeile mit u. a. `dt_us` (Intervall zwischen zwei
Titel-Frames in µs). Auswertung: `dt_us` sortieren, Median und p95 ablesen; 33 400 µs
entsprechen 30 fps, 16 700 µs 60 fps. Frame Generation verdoppelt nur die *gezeigten*
Bilder – die Titel-Frames im Log bleiben bei 30.

Weitere Schalter von `start.ps1`: `-Force` (startet trotz laufender Instanz),
`-Extra "<argumente>"` (unverändert an `larp.exe`).

---

## Aufbau des Pakets

```
larp-Zer0-AMD\
  setup.cmd                Assistent: prüft, fragt Spieleordner, Preflight
  configure.cmd            Spieleordner eintragen (einmalig)
  start.cmd                startet das Spiel
  start.ps1                Starter: setzt Pfade und Variablen
  game-dir.txt             entsteht durch configure.cmd / setup.cmd
  bin\
    larp.exe               der Layer (GPL-3.0-or-later, Code unverändert)
    configure.ps1          Logik von configure.cmd
    setup.ps1              Logik von setup.cmd
    D3D12\D3D12Core.dll    Agility SDK
    fsr\                   FidelityFX Upscaler + Frame Generation + Loader
    xess\                  XeSS-Runtime (libxess.dll, libxess_fg.dll, libxell.dll)
    shader-replace\        158 Ersatzshader, gehören zu larp.exe
  config\
    options.ini            Bildrate, Stream-Budget, FSR-FG-Version
    settings.ini           Titel- und Layer-Optionen (Vorgabe)
    user.env               restliche Layer-Schalter
  mods\README.md           wo Menyoo herkommt (nicht mitgeliefert)
  data\  cache\  logs\     entstehen beim ersten Start
  SETUP.md                 Quickstart für Einsteiger, Fehlertabelle
  DOWNLOAD.md              Download-Links und Release-Text
  OPTIMIERUNGEN.md         Messungen und offene Hebel
  NOTICE.md                Lizenz, Herkunft, Fremdkomponenten
  SHA256SUMS.txt           Prüfsummen aller Dateien
  BUILD.txt                Build-Datum, Binary-Hash, Herkunft
```

---

## Wenn etwas nicht geht

| Symptom | Ursache / Lösung |
|---|---|
| `FEHLER: game-dir.txt fehlt` | `configure.cmd` wurde nicht ausgeführt. |
| `Der eingetragene Spieleordner enthält keine game_scarlett_master.exe` | Pfad falsch, Laufwerk nicht verbunden oder Ordner verschoben → `configure.cmd` erneut. |
| `larp läuft bereits (PID …)` | Eine Instanz läuft noch. Fenster schließen oder `start.cmd -Force`. |
| Fenster schließt sich sofort | `start.cmd` von der Kommandozeile starten, dann bleibt die Fehlermeldung lesbar. |
| Frame Generation fehlt / ruckelt | Im F10-Menü `frame_generation` auf `off` oder `frame_generator` auf `fsr` stellen; Treiber prüfen. |
| Texturen flackern, VRAM voll | `stream_budget` in `config\options.ini` auf z. B. `2000` setzen. |
| Viele `unknown key`-Warnungen | Erwartet, siehe oben – das Binary ignoriert diese Schlüssel. |

---

## English summary

larp-Zer0-AMD is a self-contained, redistributable starter package for the open-source
*larp* translation layer (GPL-3.0-or-later) that runs an Xbox Series title natively on
Windows. This is the **AMD branch**: it ships FidelityFX Super Resolution (FSR) upscaling
and XeSS frame generation, tuned on RDNA3 and intended for RDNA2/3/4 cards, though it also
runs on NVIDIA (switch to DLSS in the F10 menu). It contains **no game files, no mods and
no save games** — you point it at your own game folder once with `configure.cmd`, then run
`start.cmd`. Defaults are 30 fps, FSR Performance and 2× frame generation; all of them can
be changed at runtime in the in-game F10 menu. Requirements: Windows 10/11 x64, AVX2 CPU,
AMD RDNA2 or newer (16 GB VRAM recommended). Logs go to `logs\`, and `start.cmd -Measure`
writes a per-frame CSV.
