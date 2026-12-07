# hakuX for the RG52 Mini

An experimental original Xbox emulator port for the **AISLPC RG52 Mini**
running 64-bit EmuELEC. It adapts [hakuX][upstream] and the [TrimUI Smart Pro
port][trimui] for the RG52 Mini's RK3562, Cortex-A53 CPU and Mali-G52 GPU.

![Need for Speed Underground 2 running on the RG52 Mini](docs/images/rg52-gameplay.png)

*An earlier on-device gameplay test. Performance varies by game and scene.*

The **v0.1.2** release updates the emulator and corresponding source to the
latest installed RG52 build. It includes faster controller polling, menu
paging, improved one-shot cheat actions, and a vertex-offset adjustment.
See the [release notes](docs/RELEASES.md) for verification and build details.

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
