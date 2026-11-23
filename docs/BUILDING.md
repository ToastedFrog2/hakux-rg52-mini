# Building hakuX for RG52 Mini

Use Bash, Python 3.10 or newer, CMake, Ninja, Zig 0.16.0, and `llvm-strip` or AArch64 GNU strip. The cross build
targets ARM64 Linux with glibc 2.36 and CPU instructions for Cortex-A53.
The source archives are checksummed and unpack without downloading dependencies.

```bash
python3 port/unpack-sources.py
```

Copy the 64-bit SDL2 shared library from the target firmware to
`port/deps/lib/libSDL2.so`. On EmuELEC, find the actual file under
`/usr/lib/libSDL2-2.0.so.0*` and copy its contents. The device provides that
library and its Vulkan driver at runtime.

```bash
bash port/build.sh
python3 tools/package-release.py
```

The stripped executable is written to `port/dist/hakux-rg52.aarch64`. The
package and checksum are written to `release/`. Use `ZIG` for a Zig binary
outside PATH, `JOBS` to set parallel build jobs, or `RG52_STRIP` to specify
an AArch64-aware strip tool.
