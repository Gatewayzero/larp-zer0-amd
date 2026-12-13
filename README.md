# larp-Zer0-AMD

> **Download:** the package is the ZIP attached to
> [**Releases → v1.0.1**](https://github.com/Gatewayzero/larp-zer0-amd/releases/latest)
> (~140 MB). Do **not** use the green *Code → Download ZIP* button: that gives you this
> source archive — documentation and scripts only, **no binaries**. `setup.cmd` will
> refuse to run it and tell you so.

A redistributable starter package for the **larp** translation layer, which launches an
Xbox Series title natively on Windows. This is the **AMD branch**: FidelityFX Super
Resolution (FSR) plus XeSS frame generation, built and measured on a Radeon RX 7900 XT.
The package also runs on NVIDIA cards: put NVIDIA's DLSS models
(`nvngx_dlss.dll`, `nvngx_dlssg.dll` from Streamline) into `bin\dlss`, and the
F10 menu's frame generator has `dlss` rows beside `fsr` and `xess`. DLSS Frame
Generation needs an RTX 40 series or newer. The target path stays RDNA2/3/4.

The package contains **no game files**. It only ships the layer, its DLLs, a set of
replacement shaders and a configuration. You point it at your own game folder once,
after which `start.cmd` launches the game.

---

## Installation in 4 steps

The shortest route is to **double-click `setup.cmd`**: the assistant checks Windows and
the package files, asks for the game folder, runs the preflight and, if requested,
creates a desktop shortcut (`-Shortcut`).
A beginner-oriented page with an error table: `SETUP.md`. The steps below
are the same procedure done by hand.

1. **Unzip.** Extract the ZIP into a folder with write access, e.g.
   `D:\Games\larp-Zer0-AMD`. Not under `C:\Program Files` and not into a
   OneDrive-synced folder – the layer writes to `cache\` and `data\` there.
2. **Double-click `configure.cmd`.** It asks for the game folder (the folder that
   contains `game_scarlett_master.exe`) and writes `game-dir.txt` next to it. Without a
   prompt: `configure.cmd -GameDir "D:\Games\YourGame"`. `setup.cmd` performs the same
   step with additional checks.
3. **Double-click `start.cmd`.** The game launches. On the first launch
   `data\7952987A\settings.ini` and the cache are created; the first launch therefore
   takes longer (shader translation).
4. **Press `F10` in game.** The menu shows frame rate, upscaler, frame generation and
   the quality levels. Changes take effect immediately and are saved to
   `data\7952987A\settings.ini`.

Check beforehand, without launching the game:

```
start.cmd -Check
```

That shows the game folder, data/cache paths, all `LARP_*` variables and the command
line the title would be started with. Exit code 0 = everything resolved.

---

## Your save games — where they are and how to carry them over

Save games are **not** stored in the game folder, and the package ships none. The game
writes them into the package folder:

```
larp-Zer0-AMD\
└── data\
    └── 7952987A\              <- folder name = the title's Xbox title ID
        ├── saves\             <- your save games; this is the part you copy
        ├── settings.ini       <- the layer's own settings (the ones F10 edits)
        ├── menu_style.ini
        ├── crashes.log        <- diagnostics
        └── temp\              <- crash dumps, can grow large
```

`start.cmd` sets `LARP_DATA_DIR` to `<package>\data` on every launch. That is why
everything stays inside the package folder: nothing is written into the game folder and
nothing into your user profile.

**Moving saves from another copy of the layer**

1. Close the game — check Task Manager for a leftover `larp.exe`.
2. In the old folder open `data\` and copy the folder named after the title ID
   (`7952987A` for this title) into `data\` of the new package. Only `saves\` is
   strictly required; `settings.ini` additionally keeps your F10 settings.
3. Launch the game. The saves are picked up on the next start — there is no import
   dialog and nothing to convert.
4. Skip `temp\` and `crashes.log` when copying: leftovers from crashed runs, easily
   several hundred MB.

**First-time install?** Leave `data\` empty. The game creates the folder on the first
launch and starts with a fresh profile.

The title ID in the path differs per game — `7952987A` is the one for this title. If
several IDs exist under `data\`, copy the one your current install uses.

> **Different drive?** If `data\` has to live elsewhere, set `LARP_DATA_DIR` before
> launching (e.g. `set LARP_DATA_DIR=D:\larp-data`). Without it the layer falls back to
> `%LOCALAPPDATA%\larp\data`.

---

## What is NOT included

| Deliberately missing | Why |
|---|---|
| Game files (`game_scarlett_master.exe` and everything alongside it) | You own the game; none of it is redistributed here. |
| Save games, profiles | They are personal and do not belong in someone else's package. |
| Mods (Menyoo & co.) | Third-party content, redistribution unsettled. Link to fetch them yourself: `mods\README.md`. |
| Measurement logs from the original build | They contain measurement series and local paths. New logs are created in `logs\`. |

The package writes exclusively inside its own folder (`data\`, `cache\`, `logs\`).
The game folder remains untouched.

---

## Requirements

- Windows 10 or 11, x64
- CPU with **AVX2** (Intel Haswell / AMD Zen 1 or newer)
- GPU: **AMD RDNA2/3/4** (RX 6000/7000/9000) – NVIDIA works, but is not the target path
- **16 GB VRAM recommended**, 12 GB works with shorter texture distances, 8 GB only with
  `stream_budget` in `config\options.ini`
- Your own, legally obtained game folder containing `game_scarlett_master.exe`
- approx. 205 MB for the package, plus **10 GB free** for the shader/pipeline cache on the first launch
- Current driver (AMD Adrenalin; FSR frame generation needs a driver that offers it)

---

## Package defaults

| Setting | Value | Where |
|---|---|---|
| Frame rate | 30 fps (Xbox value) | `config\options.ini`, `config\settings.ini` |
| Upscaler | FSR, Performance mode (1920×1080 internal at 4K) | `config\settings.ini` |
| Frame generation | 2× via **XeSS** (30 → 60 displayed frames) | `config\settings.ini` |
| Window mode | Borderless (no mode switch on Alt-Tab) | `config\user.env` |
| Pacing | `LARP_EVEN_PACING=1`, PSO waits capped at 4 ms | `config\user.env` |

All four display switches can be changed in the F10 menu; the package does not force
them through environment variables. To restore the defaults, delete
`data\7952987A\settings.ini` and restart.

Fine-tuning for other hardware is provided but commented out in `config\user.env`
(thread count, retained mips) and `config\options.ini` (`stream_budget` for overflowing
VRAM). Every line there is commented.

---

## Logs and measurements

- `logs\play.log` – standard output and error output of the layer, overwritten on each
  launch. It also records whether FSR, FSR frame generation and the replacement shaders
  were loaded. Lines such as `unknown key ... ignored` are expected: the bundled binary
  does not recognise some of the keys from `settings.ini`.
- `logs\frames-<date>-<time>.csv` – only with `-Measure`.

Measurement run:

```
start.cmd -Measure
```

This writes one line per title frame, containing among other things `dt_us` (interval
between two title frames in µs). Analysis: sort `dt_us`, read off median and p95;
33,400 µs correspond to 30 fps, 16,700 µs to 60 fps. Frame generation only doubles the
*displayed* frames – the title frames in the log stay at 30.

Further switches of `start.ps1`: `-Force` (starts despite a running instance),
`-Extra "<arguments>"` (passed unchanged to `larp.exe`).

---

## Package layout

```
larp-Zer0-AMD\
  setup.cmd                assistant: checks, asks for game folder, preflight
  configure.cmd            register game folder (one-time)
  start.cmd                launches the game
  start.ps1                launcher: sets paths and variables
  game-dir.txt             created by configure.cmd / setup.cmd
  bin\
    larp.exe               the layer (GPL-3.0-or-later, code unchanged)
    configure.ps1          logic behind configure.cmd
    setup.ps1              logic behind setup.cmd
    D3D12\D3D12Core.dll    Agility SDK
    fsr\                   FidelityFX upscaler + frame generation + loader
    xess\                  XeSS runtime (libxess.dll, libxess_fg.dll, libxell.dll)
    shader-replace\        158 replacement shaders, belong to larp.exe
  config\
    options.ini            frame rate, stream budget, FSR-FG version
    settings.ini           title and layer options (defaults)
    user.env               remaining layer switches
  mods\README.md           where Menyoo comes from (not bundled)
  data\  cache\  logs\     created on the first launch
  SETUP.md                 quickstart for beginners, error table
  DOWNLOAD.md              download links and release text
  OPTIMIERUNGEN.md         measurements and open levers
  NOTICE.md                license, provenance, third-party components
  SHA256SUMS.txt           checksums of all files
  BUILD.txt                build date, binary hash, provenance
```

---

## When something does not work

| Symptom | Cause / solution |
|---|---|
| `FEHLER: game-dir.txt fehlt` | `configure.cmd` was not run. |
| `… enthält keine game_scarlett_master.exe` | Wrong path, drive not connected, or folder moved → run `configure.cmd` again. |
| `larp läuft bereits (PID …)` | An instance is still running. Close the window or use `start.cmd -Force`. |
| Window closes immediately | Start `start.cmd` from the command line, then the error message stays readable. |
| Frame generation missing / stuttering | In the F10 menu set `frame_generation` to `off` or `frame_generator` to `fsr`; check the driver. |
| Textures flickering, VRAM full | Set `stream_budget` in `config\options.ini` to e.g. `2000`. |
| Many `unknown key` warnings | Expected, see above – the binary ignores these keys. |
