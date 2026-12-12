# larp-Zer0-AMD — Download and Release Notes

This file is the template for the release description on GitHub.

## Download

ZIP: <https://github.com/Gatewayzero/larp-zer0-amd/releases/latest>

SHA-256: published on the release page and in `larp-Zer0-AMD.zip.sha256` next to
the ZIP. A ZIP cannot contain its own hash — as soon as the hash is written into
the archive, the hash changes again. Those two sources are therefore always the
authoritative ones.

Unpacked size: 205 MB (184 files) · License: GPL-3.0-or-later · Build date: 2026-12-12

## Source code

Repository: <https://github.com/Gatewayzero/larp-zer0-amd> · branch `main`

The binary is based on `larp-amd-enhanced`, commit `eedc6c3`. Every change on top
of that baseline is traceable in the repository as a commit or patch — including
the 238 replaced bytes in the embedded path strings (see `NOTICE.md`).

## What this is

Starter package for the **larp** translation layer, which launches an Xbox Series
game natively on Windows. AMD branch: FidelityFX Super Resolution plus XeSS Frame
Generation, measured on a Radeon RX 7900 XT.

Included: the layer (`bin\larp.exe`), the DirectX 12 Agility SDK, the FSR and XeSS
runtimes, 158 replacement shaders, configuration, launch scripts, setup wizard.

**Not** included: game files, save games, logs, Menyoo or other mods.
Your own legitimate copy of the game is required.

## Three-step install

1. Unpack the ZIP (not into `C:\Program Files`, not into a OneDrive folder).
2. Double-click `setup.cmd` and select the game folder (the folder containing
   `game_scarlett_master.exe`). The wizard checks Windows, the package files and
   the game folder, and runs a preflight that starts nothing.
3. Double-click `start.cmd`. The first launch takes longer (shader translation).
   In-game, `F10` opens the image menu. `start.cmd -Measure` writes a frame log.

Details, troubleshooting table and Windows graphics settings: `SETUP.md`.
Defaults: 30 fps, FSR Performance, 2× frame generation via XeSS.

## Requirements

- Windows 10 or 11, 64-bit
- CPU with AVX2 (Intel Haswell / AMD Zen 1 or newer)
- AMD RDNA2/3/4 recommended (16 GB VRAM); NVIDIA works but is not the target path
- 205 MB for the package, 10 GB free for the shader cache on first launch
- Current graphics driver

## Checksums

Every file individually: `SHA256SUMS.txt` in the package, verify with

```
sha256sum -c SHA256SUMS.txt
```

## No affiliation with the game's manufacturer

This package is not affiliated with the manufacturer or publisher of the game, and
is neither supported nor endorsed by them. Trademarks and product names belong to
their respective owners. License and provenance: `NOTICE.md`.
