#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
[ -r source/native/CMakeLists.txt ] || { echo 'Run python3 port/unpack-sources.py first from the repository root.' >&2; exit 1; }
[ -r deps/lib/libSDL2.so ] || { echo 'Copy the target firmware SDL2 library to port/deps/lib/libSDL2.so.' >&2; exit 1; }
STRIP="${RG52_STRIP:-}"
if [ -z "$STRIP" ]; then
    STRIP=$(command -v llvm-strip || command -v aarch64-linux-gnu-strip || true)
fi
[ -n "$STRIP" ] || { echo 'Install llvm-strip or set RG52_STRIP to an AArch64 strip tool.' >&2; exit 1; }
VERSION=v0.1.2
REMAP="-ffile-prefix-map=$PWD=."
cmake -S source/native -B build/core -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$PWD/toolchains/rg52.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DHAKUX_LTO=ON -DHAKUX_XBOX2=ON \
    -DCMAKE_C_FLAGS="$REMAP" -DCMAKE_CXX_FLAGS="$REMAP" \
    -DENABLE_LIBCXX=ON -DNC_DEPS="$PWD/deps" \
    -DOVERRIDE_HASH=52018bf46a8279b22bce738548ab3f40db467064 \
    -DOVERRIDE_VERSION="hakux-rg52-${VERSION}"
python3 state-sizes.py
cmake --build build/core --target xboxrun -j "${JOBS:-6}"
mkdir -p dist
"$STRIP" -s --remove-section=.comment -o dist/hakux-rg52.aarch64 build/core/xboxrun
chmod +x dist/hakux-rg52.aarch64
