# NOTICE — larp-Zer0-AMD

## License

`bin\larp.exe` and the scripts of this package that it loads are licensed under the
**GNU General Public License, version 3 or later (GPL-3.0-or-later)**.

The complete license text is available at <https://www.gnu.org/licenses/gpl-3.0.txt>.
Redistribution and modification are permitted as long as the source code remains
available and this license is included. There is no warranty.

## Provenance

The layer emerged from several open predecessor projects:

- **VIctory** by *Marvisak* — the original layer that the HLE layer builds on
- **Darner** — a follow-up project in the same line
- **larp** — the fork whose source tree this binary is based on
  (branch `larp-amd-enhanced`, commit `eedc6c3`, built locally on 2026-12-12)
- **Other earlier builds in the same line** — consulted as a reference for behavior
  and switches; no code was taken from them

This package is a **redistribution** of the build, not an original development of the
layer. Nothing in the binary's code was changed; the only modifications are 238 bytes
in embedded path strings (user name, installation folder), which are never emitted at
runtime. The launch scripts and configuration were rewritten generically so that the
package can start on other machines. For SHA-256 see `BUILD.txt` and `SHA256SUMS.txt`.

## Source code

The complete source code of this package, as required by the GPL, is publicly available at

    https://github.com/Gatewayzero/larp-zer0-amd

(project ID 90222938, group `gateway-zer0-group`, branch `main`). The full source tree
is kept there: the layer, its launch scripts, the configuration and the generation of
the replacement shaders.

The binary is based on the `larp-amd-enhanced` branch, commit `eedc6c3`. All changes
relative to that baseline — including the 238 replaced bytes in the embedded path
strings and the generically rewritten launch scripts — are traceable in the repository
as a commit or patch. Anyone who wants to redistribute the package can reconcile
source and binary with them (`git log`, `git diff eedc6c3..main`).

## Third-party components (not under the GPL)

These files are included unmodified and are subject to their manufacturers' licenses:

| File / folder | Manufacturer | Note |
|---|---|---|
| `bin\fsr\amd_fidelityfx_*.dll` | Advanced Micro Devices | AMD FidelityFX SDK (MIT license); redistribution of the unmodified DLLs is permitted |
| `bin\xess\libxess.dll`, `libxess_fg.dll`, `libxell.dll` | Intel | Intel XeSS SDK; use and redistribution subject to the terms of the Intel license |
| `bin\D3D12\D3D12Core.dll` | Microsoft | DirectX 12 Agility SDK (MIT license) |
| `bin\shader-replace\*` | generated from the larp project | output of the shader translation; subject to the project's GPL |

To run the package without XeSS Frame Generation, you can delete `bin\xess\`; in the
F10 menu, select `frame_generator = fsr` instead.

## No affiliation with the game's manufacturer

This package is in **no way affiliated** with the manufacturer or publisher of the game
and is neither supported nor endorsed by them. It contains no game files, no save games
and no copyrighted game content. Use requires your own legitimate copy of the game.
Trademarks and product names belong to their respective owners.

## Mods

Mods are **not** included. The link in `mods\README.md` points to the original project;
downloads and use there are governed by its terms.
