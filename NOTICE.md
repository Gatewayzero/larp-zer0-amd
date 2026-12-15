# NOTICE — larp-Zer0-AMD

## License

`bin\larp.exe` and the scripts of this package that it loads are licensed under the
**GNU General Public License, version 3 or later (GPL-3.0-or-later)**.

The complete license text is available at <https://www.gnu.org/licenses/gpl-3.0.txt>.
Redistribution and modification are permitted as long as the source code remains
available and this license is included. There is no warranty.

## Provenance

The layer emerged from several open predecessor projects:

- **VIctory** by *Marvisak* — the original layer that the HLE surface builds on
- **Darner** by *tyr0nsur* and contributors — DualSense HID, prompts, `nv-profile`, HDR10
- **larp** by *gamingwithhomie* and contributors — the fork this line of work follows
- **SousaTrashBin's larp** by *SousaTrashBin* — two shadow shader fixes and the XeSS
  frame-generation swap-chain path (`b81efec6`)
- **VODKA** by *skuza-oss* and contributors — the shadow shader fixes
- **SAS CNF LARP LAUNCHER** by *SASKOMANDO* — the 4.7.3-based source tree this binary is
  built from (branch `sas`, on larp-amd 4.7.3), including its GPU path (deferred command
  lists, join wake, residency priorities, fed-heap upload, narrowed heap search, 16 MB
  texture blocks), the in-game phone web apps and the frame-generation wiring

This package is a **build** of that tree with a small, documented set of changes, not an
original development of the layer. The changes are:

1. `crates/larp-gpu/src/overlay.rs`, `overlay/panels.rs`, `overlay/font.rs` — the corner
   performance panel's violet design (palette, bars, separators, thin font cells), the
   `LARP-ZER0` banner with the F9 key, the corner's scale, and its placement a quarter of
   the output's height below the corner
2. `crates/larp-hle/src/phone/hooks.rs` — the TikTok tile removed from the phone's home
   screen list (YouTube, DuckDuckGo and this package's own tile stay)
3. `crates/larp-hle/src/phone/sas-icon.rgba` — this package's phone tile picture
   (256x256 RGBA8, LightCraft "GateZer0")

Nothing else was touched; everything else in the binary is the upstream tree as it was.
`BUILD.txt` lists the changes file by file, together with the measurements.

In the binary's debug information the build machine's user name and build folder were
replaced by equally long placeholders (`user0`, `pkgs000\setup00`): 167 path strings, no
offset moved, no code changed. The launch scripts and the configuration were rewritten
generically so the package starts on any machine.

## Source code

The source of the package's scripts and configuration is kept at

    https://github.com/Gatewayzero/larp-zer0-amd

**The complete source of `bin\larp.exe`** — the tree it is built from, with the changes
this package makes — is published in two places:

    https://github.com/Gatewayzero/larp-zer0-amd/source/1.1.0-rc3/   (in this repository)
    https://github.com/Gatewayzero/larp-zer0-amd-source              (tag v1.1.0-rc3)

That repository's `ZER0-CHANGES.md` lists the changed files, the exact build command
(`LARP_RELEASE_VERSION=1.1.0-rc3`, `cargo build --release -p larp`) and the credits. Its
base is *SASKOMANDO*'s SAS CNF LARP launcher tree named above, which is itself the fork of
**larp** (on **VIctory** by *Marvisak*) with the shadow shader fixes of **VODKA** and
**SousaTrashBin** and the 4.7.3 GPU path.

## Third-party components (not under the GPL)

These files are included unmodified and are subject to their manufacturers' licenses:

| File / folder | Manufacturer | Note |
|---|---|---|
| `bin\fsr\amd_fidelityfx_*.dll` | Advanced Micro Devices | AMD FidelityFX SDK (MIT license); redistribution of the unmodified DLLs is permitted |
| `bin\xess\libxess.dll`, `libxess_fg.dll`, `libxell.dll` | Intel | Intel XeSS SDK; use and redistribution subject to the terms of the Intel license |
| `bin\dlss\nvngx_dlss.dll`, `nvngx_dlssg.dll` | NVIDIA | DLSS models from Streamline 2.14.16, signed and unmodified; NVIDIA's license text ships beside them |
| `bin\D3D12\D3D12Core.dll` | Microsoft | DirectX 12 Agility SDK (MIT license) |
| `bin\shader-replace\*` | generated from the layer's sources | output of the shader translation; subject to the project's GPL |

To run the package without XeSS Frame Generation, delete `bin\xess\` and set
`frame_generator = fsr` in the F10 menu.

## No affiliation with the game's manufacturer

This package is in **no way affiliated** with the manufacturer or publisher of the game
and is neither supported nor endorsed by them. It contains no game files, no save games
and no copyrighted game content. Use requires your own legitimate copy of the game.
Trademarks and product names belong to their respective owners.

## Mods

Mods are **not** included and there is no folder for them in this package.
