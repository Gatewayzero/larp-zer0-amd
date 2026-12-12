# Mods — not bundled

This package contains **no** mods. The folder `mods\` is empty and only serves as
a drop location in case you want to add something yourself.

## Menyoo DX12 v4.1.0

Source: <https://github.com/joeplenty/menyoo-dx12/releases/tag/v4.1.0>
(ZIP `Menyoo-DX12-v4.1.0-Windows-x64.zip`,
SHA-256 `C9B9ACE451625317C0C6F562290246F4B72B9CB0573E951F7CEC2DA9895D0C1F`)

Download Menyoo there yourself; for licensing reasons it is not part of this
package.

Unpack in "mods folder mode": place `MenyooDX12.dll` and the folder `menyooStuff\`
into `mods\` (`mods\MenyooDX12.dll`, `mods\menyooStuff\...`). Menyoo then
hooks itself into DXGI; `dxgi.dll` in the game folder stays untouched.

Menyoo opens with **F4** by default — F7 is the first-person toggle in the layer.
Anyone used to F7 changes the key in `mods\menyooStuff\menyooConfig.ini`.

Mods not included and the reasons for that are in the original build; the rule here:
third-party content is not passed on, only linked.
