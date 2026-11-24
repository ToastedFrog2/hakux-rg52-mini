# Installation and recovery

This package targets the AISLPC RG52 Mini running stock 64-bit EmuELEC with
a working Mali Vulkan driver. It uses the system SDL2 and Vulkan libraries.

1. Unzip the release on your computer. Open the EmuELEC ROM partition
   (often named `EEROMS`).
2. Copy `Install hakuX RG52 Mini.sh` into `ports_scripts/` on the card.
   Copy the `hakux-rg52-install` folder into `ports/`. The ZIP already
   places both items in those folders. Merge with existing folders when asked.
3. Put at least one supported game image in `Xbox/` on the card. Create the
   folder if needed.
4. Boot the RG52 Mini. Open **Ports** and select **Install hakuX RG52 Mini**.
   EmulationStation reloads when the offline installer finishes. Open **Xbox**
   to select a game.

If the installer does not appear, check that its `.sh` file is directly
inside `ports_scripts/` and reboot. If installation fails, check
`hakuX-RG52-Install.log` at the root of the ROM card.

The installer verifies its payload before updating the Xbox system and
refreshing EmulationStation. Use the `Xbox` directory at the root of the ROM
card. On the handheld this is `/storage/roms/Xbox`. Xbox ISO or XISO images
can be selected from the console list. For a FAT32 card, a gzip-compressed
SquashFS container under 4 GiB can hold one ISO larger than 4 GiB. The launcher
mounts the container read-only and releases it when the game exits.

## Controls

- **Home/Guide** or **Select + X** opens settings.
- **B** closes settings.
- Hold **Start + Select** for about 1.2 seconds to return to EmulationStation.
- Use **Apply Settings and Restart Game** for render scale or LAN changes.

## Backups

The emulator lives in `/storage/roms/ports/hakux-emuelec`. Its `hdd` and
`profiles` directories hold saves and per-game settings. Keep these when
upgrading. The first install saves existing emulator scripts, the previous
RG52 executable if present, and the console XML in
`/storage/backup/hakux-rg52-install`. To roll back an upgrade, exit the
emulator and restore the saved files to their original paths, then restart
EmulationStation. For a fresh install, restore the saved `es_systems.cfg` to
hide the new console and retain game images and saves on the ROM card.
