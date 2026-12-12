# SETUP — larp-Zer0-AMD in vier Schritten

Diese Seite ist für Einsteiger: kein Vorwissen, kein Kommandozeilen-Wissen nötig.
Wer mehr wissen will: `README.md` (Details), `OPTIMIERUNGEN.md` (Messungen),
`NOTICE.md` (Lizenz und Herkunft).

**Was du brauchst:** Windows 10 oder 11 (64 Bit), eine eigene rechtmäßige Kopie des
Spiels, ca. 205 MB Platz für das Paket und **10 GB frei** für den Shader-Cache beim
ersten Start. Eine CPU mit AVX2 (Intel Haswell / AMD Zen 1 oder neuer).

---

## Schritt 1 — Entpacken

ZIP in einen **eigenen Ordner mit Schreibrechten** entpacken, zum Beispiel
`D:\Spiele\larp-Zer0-AMD`.

- **Nicht** nach `C:\Program Files` (dort darf das Paket nicht schreiben).
- **Nicht** in einen OneDrive-synchronisierten Ordner (Synchronisation stört `cache\`).
- Nach dem Entpacken muss neben `setup.cmd` ein Ordner `bin\` mit `larp.exe` liegen.
  Fehlt `bin\`, wurde nur ein Teil entpackt.

> **Screenshot-Platzhalter:** `![Schritt 1: ZIP entpacken](docs/screenshots/01-entpacken.png)`
> *Bildinhalt: Explorer mit „Alle extrahieren…“, Zielordner `D:\Spiele\larp-Zer0-AMD`.*

## Schritt 2 — `setup.cmd` doppelklicken

Der Assistent prüft Windows und die Paketdateien, fragt nach dem Spieleordner und
macht den Preflight. Er startet **nichts** und ändert nichts außerhalb des Paketordners.

Gefragt wird nach dem Ordner, in dem **`game_scarlett_master.exe`** liegt — also der
oberste Spieleordner, nicht ein Unterordner davon. Im Dialog dorthin navigieren oder
den Pfad aus der Explorer-Adresszeile einfügen.

Ohne Rückfragen (z. B. für eine Verknüpfung oder ein Skript):

```
setup.cmd -GameDir "D:\Spiele\DeinSpiel"
setup.cmd -GameDir "D:\Spiele\DeinSpiel" -Shortcut
```

`-Shortcut` legt zusätzlich eine Verknüpfung „larp-Zer0-AMD starten“ auf den Desktop.

> **Screenshot-Platzhalter:** `![Schritt 2: setup.cmd](docs/screenshots/02-setup.png)`
> *Bildinhalt: Konsolenfenster mit „1/5 Windows und Prozessor“ bis „Fertig.“, grüne [ok]-Zeilen.*

Exit-Codes des Assistenten: `0` = fertig, `1` = Voraussetzung fehlt (Windows-Version,
64 Bit, Paketdateien, Preflight), `2` = kein Spieleordner angegeben.

## Schritt 3 — `start.cmd` doppelklicken

Das Spiel startet. Der **erste Start dauert länger** (Shader-Übersetzung, Cache wird
angelegt). Danach liegt der Cache in `cache\` und der Start ist schnell.

Vorher prüfen, ohne das Spiel zu starten:

```
start.cmd -Check
```

Das zeigt Spieleordner, Daten-/Cache-Pfade, alle `LARP_*`-Variablen und die
Kommandozeile. Exit-Code `0` = alles aufgelöst. `-Check` legt nichts an.

> **Screenshot-Platzhalter:** `![Schritt 3: start.cmd -Check](docs/screenshots/03-check.png)`
> *Bildinhalt: Ausgabe von `start.cmd -Check` mit Pfadliste und `exit 0`.*

## Schritt 4 — Im Spiel `F10` drücken

Das Menü zeigt Bildrate, Upscaler, Frame Generation und die Qualitätsstufen.
Vorgaben des Pakets: **30 fps**, **FSR Performance**, **2× Frame Generation über XeSS**.
Änderungen wirken sofort und landen in `data\7952987A\settings.ini`.

Messlauf (eine CSV-Zeile pro Titel-Frame in `logs\`):

```
start.cmd -Measure
```

> **Screenshot-Platzhalter:** `![Schritt 4: F10-Menü](docs/screenshots/04-f10.png)`
> *Bildinhalt: F10-Overlay im Spiel mit Frame-Rate, Upscaler und Frame-Generation-Zeile.*

---

## Windows-Grafikeinstellungen (einmal, empfohlen)

Windows entscheidet sonst selbst, welche GPU und welches Stromprofil das Programm
bekommt. Bei einem Notebook mit zwei Grafikchips ist das der häufigste Grund für
„läuft, aber ruckelt“.

1. **Einstellungen → System → Bildschirm → Grafik** (Windows 11) bzw.
   **Grafikeinstellungen** (Windows 10).
2. **Anwendung hinzufügen → Durchsuchen** → `larp-Zer0-AMD\bin\larp.exe`.
3. Auf **Optionen** → **Hohe Leistung** stellen (die dedizierte AMD-Karte).
4. Zusätzlich: **Einstellungen → System → Netzbetrieb & Akku → Energiemodus** auf
   „Beste Leistung“ (am Netzteil).
5. AMD Adrenalin aktuell halten. FSR Frame Generation braucht einen Treiber, der sie
   anbietet; bei alten Treibern bleibt das Bild bei 30 fps.

Spieleordner, `data\`, `cache\` und `logs\` bleiben davon unberührt.

---

## Wenn etwas nicht geht

| Symptom | Ursache | Lösung |
|---|---|---|
| `FEHLER: game-dir.txt fehlt` oder „kein Spieleordner angegeben“ | `setup.cmd`/`configure.cmd` wurde nicht ausgeführt oder abgebrochen. | `setup.cmd` doppelklicken; oder `setup.cmd -GameDir "D:\Spiele\DeinSpiel"`. Der Ordner muss `game_scarlett_master.exe` direkt enthalten. |
| `game_scarlett_master.exe nicht gefunden` / „keine game_scarlett_master.exe“ | Falscher Ordner (eine Ebene zu tief), Laufwerk nicht verbunden, Ordner verschoben. | Den **obersten** Spieleordner wählen. Der Assistent nennt einen Ordner eine Ebene tiefer, wenn er dort fündig wird. |
| Fehlende DLL: Meldung zu `D3D12Core.dll`, `libxess*.dll`, `amd_fidelityfx_*.dll`, Absturz beim Start | Paket unvollständig entpackt, oder Datei vom Virenscanner entfernt. | ZIP erneut vollständig entpacken (`bin\D3D12`, `bin\fsr`, `bin\xess` müssen existieren). Prüfsummen: `sha256sum -c SHA256SUMS.txt`. |
| Antivirus blockt / `larp.exe` verschwindet nach dem Entpacken | Unbekannte, unsignierte EXE, die ein fremdes Spiel startet — ein typischer Heuristik-Treffer. | Ordner als Ausnahme hinzufügen (Defender: *Viren- & Bedrohungsschutz → Einstellungen → Ausschlüsse*). Datei aus dem ZIP wiederherstellen. Prüfsumme gegen `SHA256SUMS.txt` bestätigt, dass die Datei unverändert ist. |
| Absturz sofort beim Start, Meldung zu `AVX2` / „illegal instruction“ | CPU ohne AVX2 (vor Intel Haswell bzw. AMD Zen 1). | Keine Einstellung hilft; das Paket braucht AVX2. Auf einem Rechner mit AVX2 nutzen. |
| Ruckeln, Texturen flackern, VRAM voll, „out of memory“ | VRAM zu klein für die Vorgaben (16 GB empfohlen, 8 GB kritisch). | In `config\options.ini` `stream_budget = 2000` setzen; im F10-Menü `texture_detail` auf „1 level down“, `frame_generation` auf `off`. |

Weitere Symptome (doppelte Instanz, sofort schließendes Fenster, viele
`unknown key`-Warnungen) stehen in der Tabelle in `README.md`.

---

## English summary

larp-Zer0-AMD is a self-contained starter package for the open-source *larp*
translation layer (GPL-3.0-or-later) that runs an Xbox Series title natively on
Windows. Unzip it into a writable folder (not `Program Files`, not a OneDrive-synced
folder), double-click `setup.cmd`, and point it at the folder that contains
`game_scarlett_master.exe`; the assistant checks Windows 10/11 x64 and the package
files, writes `game-dir.txt`, runs a preflight (`start.ps1 -Check`) that starts
nothing, and optionally creates a desktop shortcut (`-Shortcut`). Then double-click
`start.cmd`; the first launch is slower because shaders are compiled into `cache\`.
Press `F10` in game to change frame rate, upscaler and frame generation; run
`start.cmd -Measure` for a per-frame CSV in `logs\`. Requirements: Windows 10/11 x64,
an AVX2 CPU, an AMD RDNA2/3/4 card (16 GB VRAM recommended; NVIDIA works but is not
the target). In Windows graphics settings, set `bin\larp.exe` to *High performance*.
The package contains no game files, no saves and no mods. Source code:
<https://gitlab.com/gateway-zer0-group/larp-zer0-amd>.
