# source/ — the source code of each release

Every package release of `larp-Zer0-AMD` has its complete source here, in a folder named
after the version. The binary in the release's ZIP is built from exactly the tree in that
folder.

| Folder | Release | State |
|---|---|---|
| `1.1.0-rc3/` | [v1.1.0-rc3](https://github.com/Gatewayzero/larp-zer0-amd/releases/tag/v1.1.0-rc3) | complete source, `LARP_RELEASE_VERSION=1.1.0-rc3` (adds the raw mouse reader on its own thread, `ZER0-CHANGES.md` items 6–8) |
| `1.1.0-rc2/` | [v1.1.0-rc2](https://github.com/Gatewayzero/larp-zer0-amd/releases/tag/v1.1.0-rc2) | complete source, `LARP_RELEASE_VERSION=1.1.0-rc2` |

Each folder is a self-contained Rust workspace:

```powershell
cd source\1.1.0-rc2
$env:LARP_RELEASE_VERSION = "1.1.0-rc2"
$env:VODKA_BUILD_ID      = "1.1.0-rc2"
cargo build --release -p larp        # -> target\release\larp.exe
```

Requirements: Windows 10/11 x64, Rust stable (`rust-toolchain.toml` pins 1.98.1),
Visual Studio 2022 C++ build tools, Windows 10/11 SDK (`dxc.exe` compiles the replacement
shaders). `LARP_RELEASE_VERSION` is not optional — without it the build stops at
`error: environment variable LARP_VERSION not defined at compile time`.

What this package changes in the tree, file by file, is in each folder's
`ZER0-CHANGES.md`. Credits and provenance are in `README.md` of that folder, in the
package's `NOTICE.md`, and in the project's root `NOTICE.md`.

The build output (`target/`) is not committed — it is created by the build and contains
local paths. Before every release the tree is scanned for personal paths (user name,
machine name, game folder, build folder) in text files and in the two binary files it
carries (`crates/larp-formats/src/bcpack/bcpack-tables.bin`,
`crates/larp-hle/src/phone/sas-icon.rgba`).
