#!/bin/bash
# EmulationStation's Xbox console passes the selected ISO as its first argument.
set -u
ROM="${1:-}"
[ -f "$ROM" ] || { printf 'Xbox image not found: %s\n' "$ROM" >&2; exit 2; }
exec /bin/bash /storage/roms/ports/hakux-emuelec/display-session.sh \
    /bin/bash /storage/roms/ports/hakux-emuelec/disc-container.sh \
    /storage/roms/ports/hakux-emuelec/run.sh "$ROM"
