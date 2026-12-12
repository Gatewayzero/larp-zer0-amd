# SETUP — larp-Zer0-AMD in four steps

> You need the ZIP from [**Releases**](https://github.com/Gatewayzero/larp-zer0-amd/releases/latest),
> not the *Code → Download ZIP* archive — that one has no binaries and cannot run.

This page is for beginners: no prior knowledge, no command-line knowledge required.
If you want more: `README.md` (details), `OPTIMIERUNGEN.md` (measurements),
`NOTICE.md` (license and provenance).

**What you need:** Windows 10 or 11 (64-bit), your own legally obtained copy of the
game, approx. 205 MB of space for the package and **10 GB free** for the shader cache on
the first launch. A CPU with AVX2 (Intel Haswell / AMD Zen 1 or newer).

---

## Step 1 — Unzip

Extract the ZIP into a **dedicated folder with write access**, for example
`D:\Games\larp-Zer0-AMD`.

- **Not** into `C:\Program Files` (the package is not allowed to write there).
- **Not** into a OneDrive-synced folder (synchronisation interferes with `cache\`).
- After extracting, a folder `bin\` containing `larp.exe` must sit next to `setup.cmd`.
  If `bin\` is missing, only part of the archive was extracted.

> **Screenshot placeholder:** `![Step 1: unzip the ZIP](docs/screenshots/01-unzip.png)`
> *Image content: Explorer with "Extract All…", destination folder `D:\Games\larp-Zer0-AMD`.*

## Step 2 — Double-click `setup.cmd`

The assistant checks Windows and the package files, asks for the game folder and runs
the preflight. It starts **nothing** and changes nothing outside the package folder.

You are asked for the folder that contains **`game_scarlett_master.exe`** — that is the
top-level game folder, not a subfolder of it. Navigate there in the dialog or paste the
path from the Explorer address bar.

Without any prompts (e.g. for a shortcut or a script):

```
setup.cmd -GameDir "D:\Games\YourGame"
setup.cmd -GameDir "D:\Games\YourGame" -Shortcut
```

`-Shortcut` additionally places a shortcut "Start larp-Zer0-AMD" on the desktop.

> **Screenshot placeholder:** `![Step 2: setup.cmd](docs/screenshots/02-setup.png)`
> *Image content: console window from "1/5 Windows and processor" to "Fertig.", with green [ok] lines.*

Exit codes of the assistant: `0` = done, `1` = requirement missing (Windows version,
64-bit, package files, preflight), `2` = no game folder specified.

## Step 3 — Double-click `start.cmd`

The game launches. The **first launch takes longer** (shader translation, the cache is
created). After that the cache lives in `cache\` and launching is fast.

Check beforehand, without launching the game:

```
start.cmd -Check
```

That shows the game folder, data/cache paths, all `LARP_*` variables and the command
line. Exit code `0` = everything resolved. `-Check` creates nothing.

> **Screenshot placeholder:** `![Step 3: start.cmd -Check](docs/screenshots/03-check.png)`
> *Image content: output of `start.cmd -Check` with a path list and `exit 0`.*

## Step 4 — Press `F10` in game

The menu shows frame rate, upscaler, frame generation and the quality levels.
Package defaults: **30 fps**, **FSR Performance**, **2× frame generation via XeSS**.
Changes take effect immediately and end up in `data\7952987A\settings.ini`.

Measurement run (one CSV line per title frame in `logs\`):

```
start.cmd -Measure
```

> **Screenshot placeholder:** `![Step 4: F10 menu](docs/screenshots/04-f10.png)`
> *Image content: F10 overlay in game with frame rate, upscaler and frame generation line.*

---

## Windows graphics settings (once, recommended)

Otherwise Windows decides on its own which GPU and which power profile the program
gets. On a laptop with two graphics chips this is the most common reason for
"it runs, but stutters".

1. **Settings → System → Display → Graphics** (Windows 11) or
   **Graphics settings** (Windows 10).
2. **Add an app → Browse** → `larp-Zer0-AMD\bin\larp.exe`.
3. Under **Options** → set to **High performance** (the dedicated AMD card).
4. In addition: **Settings → System → Power & battery → Power mode** set to
   "Best performance" (on mains power).
5. Keep AMD Adrenalin up to date. FSR frame generation needs a driver that offers it;
   with old drivers the image stays at 30 fps.

The game folder, `data\`, `cache\` and `logs\` are not affected by this.

---

## When something does not work

| Symptom | Cause | Solution |
|---|---|---|
| `FEHLER: game-dir.txt fehlt` or `kein Spieleordner angegeben` | `setup.cmd`/`configure.cmd` was not run or was cancelled. | Double-click `setup.cmd`; or `setup.cmd -GameDir "D:\Games\YourGame"`. The folder must contain `game_scarlett_master.exe` directly. |
| `game_scarlett_master.exe nicht gefunden` / `keine game_scarlett_master.exe` | Wrong folder (one level too deep), drive not connected, folder moved. | Choose the **top-level** game folder. The assistant names a folder one level deeper if it finds the executable there. |
| Missing DLL: message about `D3D12Core.dll`, `libxess*.dll`, `amd_fidelityfx_*.dll`, crash on launch | Package extracted incompletely, or file removed by the antivirus scanner. | Extract the ZIP completely again (`bin\D3D12`, `bin\fsr`, `bin\xess` must exist). Checksums: `sha256sum -c SHA256SUMS.txt`. |
| Antivirus blocks it / `larp.exe` disappears after extracting | Unsigned unknown EXE that launches a third-party game — a typical heuristic hit. | Add the folder as an exclusion (Defender: *Virus & threat protection → Manage settings → Exclusions*). Restore the file from the ZIP. The checksum against `SHA256SUMS.txt` confirms the file is unchanged. |
| Crash immediately on launch, message about `AVX2` / "illegal instruction" | CPU without AVX2 (pre Intel Haswell or AMD Zen 1). | No setting helps; the package requires AVX2. Use it on a machine with AVX2. |
| Stuttering, flickering textures, VRAM full, "out of memory" | VRAM too small for the defaults (16 GB recommended, 8 GB critical). | In `config\options.ini` set `stream_budget = 2000`; in the F10 menu set `texture_detail` to "1 level down", `frame_generation` to `off`. |

Further symptoms (duplicate instance, window closing immediately, many
`unknown key` warnings) are listed in the table in `README.md`.
