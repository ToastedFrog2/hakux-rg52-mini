# hakuX for the RG52 Mini

An experimental original Xbox emulator port for the **AISLPC RG52 Mini**
running 64-bit EmuELEC. It adapts [hakuX][upstream] and the [TrimUI Smart Pro
port][trimui] for the RG52 Mini's RK3562, Cortex-A53 CPU and Mali-G52 GPU.

## Install

1. Download and unzip the latest ZIP from [Releases][releases].
2. Copy the included `ports` and `ports_scripts` folders to the root of the
   EmuELEC ROM card, merging them with the existing folders.
3. Put your own game images in `Xbox/` on the card. Create that folder if needed.
4. Boot the handheld and select **Ports → Install hakuX RG52 Mini**. The
   installer runs offline and refreshes EmulationStation. Open **Xbox** once
   it detects a supported game image.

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
