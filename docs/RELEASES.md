# Releases

## v0.1.2

Updated from the RG52 Mini executable installed on the handheld and its
matching maintained source. The source includes these changes since v0.1.1:

- Controller polling interval reduced from 4 ms to 2 ms, with a higher input
  thread priority.
- L1/R1 paging in the controller mapping and extras menus, clearer labels,
  and a row counter for extras.
- One-shot ACT and SET cheat actions can be queued without persisting as
  enabled cheats.
- Indexed vertex-stream offsets use their minimum common starting point.

The distributed executable retains the installed build's executable sections.
Embedded local build paths in read-only diagnostic strings were replaced with
neutral paths of equal length. This changes the file checksum without
changing executable code, file size, or section layout. The
`tools/sanitize-binary.py` script performs this operation and verifies that
executable sections remain unchanged. Fresh builds use compiler path mapping.

The handheld executable was identified by SHA-256:

```text
cebd97f59b6c1e7271cbc35d4695b6f546e4a9ddfa75b1464f5adc87ede74554
```

The release ZIP includes its own payload hashes; the attached `SHA256SUMS`
verifies the complete ZIP. The source manifest records the corresponding
core and dependency archives. Archive ownership and timestamps are normalized.

The new package was checked for source correspondence, executable-code
identity, payload integrity, and installation behavior in a host fixture.
The sanitized package has not been launched on the handheld. The README
picture shows an earlier RG52 gameplay test, rather than a new compatibility
or frame-rate measurement.

Existing saves, game images, settings, caches, and game-specific mods are not
part of the download. An optional controller preload library already present
on some handheld installations is retained when updating; it is not bundled
with this release. The package supplies the stock SDL2 controller mapping.

## Earlier versions

v0.1.1 added the offline Ports menu installer. v0.1.0 introduced the packaged
RG52 port. Both used the earlier emulator build.
