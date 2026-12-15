# larp-Zer0-AMD

> **Download:** the package is the ZIP attached to
> [**Releases → v1.1.0-rc1**](https://github.com/Gatewayzero/larp-zer0-amd/releases/latest)
> (~170 MB). Do **not** use the green *Code → Download ZIP* button: that gives you this
> source archive — documentation and scripts only, **no binaries**. `setup.cmd` will
> refuse to run it and tell you so.

A redistributable starter package for the **larp** translation layer, which launches an
Xbox Series title natively on Windows. This is the **AMD branch**: FidelityFX Super
Resolution (FSR) plus XeSS frame generation, built and measured on a Radeon RX 7900 XT.
The package also runs on NVIDIA cards: `bin\dlss` carries NVIDIA's DLSS models
(Super Resolution and Frame Generation, from NVIDIA's Streamline 2.14.16), and
the F10 menu's frame generator has `dlss` rows beside `fsr` and `xess`. DLSS
Frame Generation needs an RTX 40 series or newer, Super Resolution an RTX card;
a current NVIDIA driver provides NGX itself. The target path stays RDNA2/3/4.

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
| Mods (Menyoo & co.) | Third-party content, redistribution unsettled. This package ships no mods at all and no folder for them. |
| Measurement logs from the original build | They contain measurement series and local paths. New logs are created in `logs\`. |

The package writes exclusively inside its own folder (`data\`, `cache\`, `logs\`).
The game folder remains untouched.

---

## Requirements

- Windows 10 or 11, x64
- CPU with **AVX2** (Intel Haswell / AMD Zen 1 or newer)
- GPU: **AMD RDNA2/3/4** (RX 6000/7000/9000) – NVIDIA works, but is not the target path
- **16 GB VRAM recommended**; below that the small-card defaults come on by themselves
  (Series S console profile, see *Cards with less than 16 GB of VRAM* below)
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
| NVIDIA Reflex | **off** (the layer's default used to be `on`); the F10 menu still offers off / on / boost | layer default |

All four display switches can be changed in the F10 menu; the package does not force
them through environment variables. To restore the defaults, delete
`data\7952987A\settings.ini` and restart.

Fine-tuning for other hardware is provided but commented out in `config\user.env`
(thread count, retained mips) and `config\options.ini` (`stream_budget` for overflowing
VRAM). Every line there is commented.

---

## Cards with less than 16 GB of VRAM

`start.ps1` reads the dedicated VRAM of the drawing adapter on every launch and, below
16 GB, applies the small-card defaults itself:

- `LARP_DYNAMIC_VRAM=1` — the layer's VRAM governor,
- `--console series-s` — the console model the title sees: Series S streams 3977 MB of textures
  and draws 1920x1080, where Series X streams 6236 MB and draws 3840x2160. On an 8 GB card the
  Series X model fills the card's own budget and goes past it with the layer's copies; a report
  showed 8321 MB used against a 6441 MB budget, ended by the driver with a removed device
  (`0x887A0006`). The same overrun is available to every card below 16 GB, because the layer's
  copies (back buffers, depth, motion vectors, kept mips) sit beside those 6236 MB — 16 GB is
  where the larger model fits again. `-Extra "--console series-x"` overrides the choice, and
  `config\options.ini` still takes a lower `stream_budget` if you want one.

### 8 GB cards: a second step

Below 9 GB the console profile alone was not enough — an RX 6600 and an RTX 4060 of 8 GB both
went over the card's budget with it. Those cards get three more things, all of them reversible:

- `--card-budget` — the layer plans against **5 GB in all on RDNA2** (RX 6000, 5120 MB) and
  **6 GB** on other cards of this class (6144 MB), or dedicated VRAM minus 1 GB where that is
  lower (a 6 GB card without RDNA2 → 5144 MB), instead of against what DXGI reports as the
  whole card.
- `--stream-budget 2560` — the title drops texture levels to fit 2.5 GB instead of Series S's
  3977 MB. The flag lowers only, so nothing grows back.
- `LARP_TEXTURE_DETAIL=2` — streamed textures two mip levels coarser at every distance, about
  three quarters off the nearest ones per level (`cardmem.rs`, `ask_texture_drop`). Resolution,
  geometry and the frame rate are untouched; it is the cheapest megabyte in the package. One
  level was not enough on a reported 8 GB card.
- On RDNA2 (RX 6000) `LARP_NO_LIVE_QUADS=all`: the driver hangs on the live-quad form of a pixel
  shader, so every pixel program is translated in the fallback form.
- `LARP_KEPT_MIPS_MB` is left at the layer's own cap of 512 MB — on 8 GB every megabyte of kept
  mips is one the streamer cannot use.

If the VRAM row of the F9 panel still sits at its budget, in this order:

| Step | Where | What it costs visually |
|---|---|---|
| `hair_gpu_memory_budget = low` (the package ships `ultra`) | `config\settings.ini` | hair strands lose volume at distance |
| Frame generation `fsr` instead of `xess` | F10 menu | XeSS keeps depth and motion copies in the card's memory besides |
| Upscaler mode `performance` | F10 menu | softer image, no memory gain in geometry |
| `LARP_TEXTURE_DETAIL=2` | `config\user.env` | textures coarser still, still no resolution loss |

A card of 10–16 GB keeps `LARP_KEPT_MIPS_MB=1024` and gets no texture drop.

One line in the console and in `logs\play.log` names the card, the detected VRAM and what was
switched on; explicit values in `config\user.env` (for the switches) and in
`config\options.ini` (for the budget) always win, and neither file is rewritten.
Resolution, upscaler and frame generation stay your choice in the F10 menu. If the VRAM row of
the F9 panel still sits at its budget, `fsr` is the lighter frame generator: Intel's XeSS keeps
depth and motion copies in the card's memory besides.

---

## "The argument ... to the -File parameter does not exist"

`configure.cmd` or `start.cmd` says that, although the `.ps1` file is in the folder: an antivirus
program (Windows Defender included) removes `.ps1` files from downloaded archives, and Windows
then reports only that the argument does not exist. Two ways out:

- **Check the protection history** — Windows Security → Virus & threat protection → Protection
  history. If a file was quarantined, restore it and allow it for this folder.
- **Extract again** with the archive's context menu → *Extract all* rather than dragging the
  files out of the ZIP preview, then check that `start.ps1` and `bin\setup.ps1` exist.

`start.ps1` lies next to `start.cmd` as in every release so far, and that is what runs. Beside it
sits `start.ps1.b64` — the same file as plain base64 text — and `start.cmd` decodes that into
`%LOCALAPPDATA%\larp\start.ps1` when `start.ps1` is not there, so a scanner that removed the
`.ps1` no longer stops the package. Setup needs no PowerShell at all: `configure.cmd` and
`setup.cmd` ask for the game folder and write `game-dir.txt` themselves.

## Frame generation: FSR, XeSS, DLSS

The F10 menu's **Frame generator** offers `fsr`, `xess` and `dlss`, and the choice is taken at
the next start (the swap chain is made then).

- **DLSS** needs an RTX 40 series or newer and a current driver. NVIDIA's models ship in
  `bin\dlss` (`nvngx_dlss.dll`, `nvngx_dlssg.dll`, from NVIDIA's Streamline release 2.14.16,
  unmodified, with NVIDIA's licence) and `start.ps1` points `LARP_DLSS_PATH` at that folder.
  NGX itself (`_nvngx.dll`) is part of the graphics driver; the layer looks for it in `bin\dlss`
  first, then in the driver's folders (the registry value `NGXCore\FullPath`), then by name.
  Nothing of NVIDIA's is redistributed beyond those two signed models.
- **fsr** works on any card. **xess** costs a swap chain and depth/motion copies of its own; on a
  small card, check the VRAM row of the F9 panel before keeping it.
- If the generator's DLLs are missing, the layer says so in `logs\play.log`
  (`no NGX core`, `frame generation by DLSS not there`) and stays off — the title keeps running.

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
    setup.cmd              guided setup (folder, preflight, shortcut)
    setup.ps1              logic behind setup.cmd
    D3D12\D3D12Core.dll    Agility SDK
    fsr\                   FidelityFX upscaler + frame generation + loader
    xess\                  XeSS runtime (libxess.dll, libxess_fg.dll, libxell.dll)
    shader-replace\        156 replacement shaders, belong to larp.exe
  config\
    options.ini            frame rate, stream budget, FSR-FG version
    settings.ini           title and layer options (defaults)
    user.env               remaining layer switches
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

---

## Credits

This package stands on the work of several open projects. All of them are
`GPL-3.0-or-later` unless marked otherwise; the credits are given in the order the
work flowed into this build.

| Project | Author(s) | What this package takes from it |
|---|---|---|
| **larp** | *gamingwithhomie* and contributors, on top of **VIctory** by *Marvisak* | the translation layer itself: the HLE surface, the D3D12 host, the shader translator, the launcher and the settings menu |
| **VIctory / Darner** | *Marvisak*, *tyr0nsur* and contributors | the origin of the layer, DualSense HID, button prompts, `nv-profile`, HDR10, the AMD `amdxc64` fixes |
| **SousaTrashBin's larp** | *SousaTrashBin* | two shadow shader fixes, and the XeSS frame-generation swap-chain path (`b81efec6`) |
| **VODKA** | *skuza-oss* and contributors | the shadow shader fixes |
| **SAS CNF LARP LAUNCHER** | *SASKOMANDO* | the 4.7.3-based source tree this binary is built from: its GPU path (deferred command lists, join wake, residency priorities, fed-heap upload, narrowed heap search), the in-game phone web apps, and the frame-generation wiring |

What this project added on top of that tree, for this release: the violet performance
panel (palette, banner reading `LARP-ZER0`, thin font cells, its drop below the corner so
the health bar stays visible), this package's phone tile picture, and the removal of the
TikTok tile. The full list is in `BUILD.txt`.

Third-party components that are **not** under the GPL and ship unmodified:

| File / folder | Owner | Licence |
|---|---|---|
| `bin\fsr\amd_fidelityfx_*.dll` | Advanced Micro Devices | AMD FidelityFX SDK (MIT) |
| `bin\xess\libxess.dll`, `libxess_fg.dll`, `libxell.dll` | Intel | Intel XeSS SDK terms |
| `bin\dlss\nvngx_*.dll` | NVIDIA | NVIDIA DLSS / Streamline terms |
| `bin\D3D12\D3D12Core.dll` | Microsoft | DirectX 12 Agility SDK (MIT) |

No game files, no game code and no game assets are part of this repository. It is not
affiliated with, endorsed or supported by the game's manufacturer or publisher.
