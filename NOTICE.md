# NOTICE — larp-Zer0-AMD

## Lizenz

`bin\larp.exe` und die von ihm geladenen Skripte dieses Pakets stehen unter der
**GNU General Public License, Version 3 oder später (GPL-3.0-or-later)**.

Der vollständige Lizenztext liegt unter <https://www.gnu.org/licenses/gpl-3.0.txt>.
Es gilt: Weitergabe und Veränderung sind erlaubt, solange der Quellcode verfügbar bleibt
und diese Lizenz mitgegeben wird. Es gibt keine Gewährleistung.

## Herkunft

Der Layer ist aus mehreren offenen Vorgängern hervorgegangen:

- **VIctory** von *Marvisak* — der ursprüngliche Layer, auf dem die HLE-Schicht aufbaut
- **Darner** — Folgeprojekt derselben Linie
- **larp** — der Fork, dessen Quellbaum diesem Binary zugrunde liegt
  (Zweig `larp-amd-enhanced`, Commit `eedc6c3`, lokal gebaut am 12.12.2026)
- **Weitere frühere Builds derselben Linie** — als Referenz für Verhalten und Schalter
  herangezogen; es wurde kein Code daraus übernommen

Dieses Paket ist eine **Weiterverteilung** des Builds, keine eigene Entwicklung des
Layers. Am Code der Binärdatei wurde nichts geändert; ersetzt sind ausschließlich
238 Bytes in eingebetteten Pfad-Strings (Benutzername, Installationsordner), die
nie zur Laufzeit ausgegeben werden. Startskripte und Konfiguration wurden generisch
neu geschrieben, damit das Paket auf fremden Rechnern startbar ist. SHA-256 siehe
`BUILD.txt` und `SHA256SUMS.txt`.

## Quellcode

Der vollständige, zur GPL passende Quellcode dieses Pakets ist öffentlich einsehbar unter

    https://gitlab.com/gateway-zer0-group/larp-zer0-amd

(Projekt-ID 90222938, Gruppe `gateway-zer0-group`, Zweig `main`). Dort liegt der
Quellbaum vollständig: der Layer, seine Startskripte, die Konfiguration und die
Erzeugung der Ersatzshader.

Ausgangsstand des Binaries ist der Zweig `larp-amd-enhanced`, Commit `eedc6c3`.
Alle Änderungen gegenüber diesem Stand — auch die 238 ersetzten Bytes in den
eingebetteten Pfad-Strings und die generisch neu geschriebenen Startskripte —
sind im Repository als Commit bzw. Patch nachvollziehbar. Wer das Paket
weitergeben will, kann Quelle und Binärdatei damit zur Deckung bringen
(`git log`, `git diff eedc6c3..main`).

## Fremdkomponenten (nicht unter der GPL)

Diese Dateien sind unverändert übernommen und unterliegen den Lizenzen ihrer Hersteller:

| Datei / Ordner | Hersteller | Hinweis |
|---|---|---|
| `bin\fsr\amd_fidelityfx_*.dll` | Advanced Micro Devices | AMD FidelityFX SDK (MIT-Lizenz); Weitergabe der unveränderten DLLs zulässig |
| `bin\xess\libxess.dll`, `libxess_fg.dll`, `libxell.dll` | Intel | Intel XeSS SDK; Nutzung und Weitergabe nach den Bedingungen der Intel-Lizenz |
| `bin\D3D12\D3D12Core.dll` | Microsoft | DirectX 12 Agility SDK (MIT-Lizenz) |
| `bin\shader-replace\*` | aus dem larp-Projekt erzeugt | Ergebnis der Shader-Übersetzung; unterliegt der GPL des Projekts |

Wer das Paket ohne XeSS-Frame-Generation betreiben will, kann `bin\xess\` löschen; im
F10-Menü ist dann `frame_generator = fsr` zu wählen.

## Keine Verbindung zum Spielehersteller

Dieses Paket steht in **keiner Verbindung** zum Hersteller oder Publisher des Spiels und
wird von ihm weder unterstützt noch gebilligt. Es enthält keine Spieldateien, keine
Spielstände und keine urheberrechtlich geschützten Spielinhalte. Voraussetzung für die
Nutzung ist eine eigene, rechtmäßige Kopie des Spiels. Marken- und Produktnamen gehören
ihren jeweiligen Inhabern.

## Mods

Mods sind **nicht** enthalten. Der Link in `mods\README.md` führt auf das Originalprojekt;
Download und Nutzung erfolgen dort nach dessen Bedingungen.
