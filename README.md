# hakuX for the RG52 Mini

An experimental original Xbox emulator port for the **AISLPC RG52 Mini**
running 64-bit EmuELEC. It adapts [hakuX][upstream] and the [TrimUI Smart Pro
port][trimui] for the RG52 Mini's RK3562, Cortex-A53 CPU and Mali-G52 GPU.

## Install

1. Download the ZIP and checksum from [Releases][releases].
2. Extract the ZIP and copy the `hakuX-RG52-Mini` folder to the root of the EmuELEC ROM card.
3. On the handheld, run this once from a root shell with no game open:

   ```bash
   bash /storage/roms/hakuX-RG52-Mini/install.sh
   ```

4. Put your own Xbox images in `Xbox/` on the ROM card. Open **Xbox** in EmulationStation.

The installer updates the existing Xbox entry and saves the original launcher
and configuration in `/storage/backup/hakux-rg52-install`. See
[installation and recovery](docs/INSTALL.md) for supported file formats and controls.

## What to expect

The core uses direct Vulkan display on the stock Mali driver, rotates the
native panel in the presenter, and supports render scales from 0.35× to 1×.
Per-game settings are stored on the ROM card. Game compatibility and speed
vary by title and scene. See the [compatibility notes](docs/COMPATIBILITY.md).

## Build and source

The source archives contain the matching emulator and dependencies. See
[build instructions](docs/BUILDING.md), [source pins](sources/SOURCES.json),
and [third-party notices](docs/LICENSES.md).

[upstream]: https://github.com/rfandango/hakuX
[trimui]: https://github.com/ToastedFrog2/hakux-trimui-smart-pro
[releases]: https://github.com/ToastedFrog2/hakux-rg52-mini/releases
