#!/bin/bash
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
APP=/storage/roms/ports/hakux-emuelec
ES=/storage/.config/emulationstation
BACKUP=/storage/backup/hakux-rg52-install
case "${1:-}" in
    --from-ports) exec >>/storage/roms/hakuX-RG52-Install.log 2>&1 ;;
    '') ;;
    *) echo 'Unknown installer option.' >&2; exit 2 ;;
esac
[ "$(id -u)" = 0 ] || { echo 'Run on the handheld as root.' >&2; exit 1; }
[ "$(uname -m)" = aarch64 ] && [ -f "$ES/es_systems.cfg" ] || {
    echo 'This installer requires a running 64-bit EmuELEC system.' >&2
    exit 1
}
grep -q ' /storage/roms ' /proc/mounts || { echo 'Mount the EmuELEC ROM card first.' >&2; exit 1; }
(cd "$HERE" && sha256sum -c SHA256SUMS)
exec 9>/tmp/halo-hakux-display.lock
flock -n 9 || { echo 'Close the running game and retry.' >&2; exit 1; }

mkdir -p "$APP" "$ES/scripts" "$BACKUP" /storage/roms/Xbox
APP_STAGE=
ES_STAGE=
ES_ACTIVE=0
cleanup() {
    if [ -n "$APP_STAGE" ]; then rm -r -- "$APP_STAGE" || :; fi
    if [ -n "$ES_STAGE" ]; then rm -r -- "$ES_STAGE" || :; fi
    if [ "$ES_ACTIVE" = 1 ]; then systemctl start emustation.service; fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP
APP_STAGE=$(mktemp -d "$APP/.install.XXXXXX")
ES_STAGE=$(mktemp -d "$ES/.hakux-install.XXXXXX")
for name in hakux-rg52.aarch64 run.sh disc-container.sh display-session.sh; do
    cp "$HERE/payload/$name" "$APP_STAGE/$name"
    chmod 755 "$APP_STAGE/$name"
done
cp -R "$HERE/licenses" "$APP_STAGE/licenses"
cp "$HERE/payload/hakux-xbox.sh" "$ES_STAGE/hakux-xbox.sh"
chmod 755 "$ES_STAGE/hakux-xbox.sh"
python3 "$HERE/payload/configure-xbox.py" "$ES/es_systems.cfg" "$ES_STAGE/es_systems.cfg"

if systemctl is-active --quiet emustation.service; then
    ES_ACTIVE=1
    systemctl stop emustation.service
fi
# Read the final XML after the frontend has saved its settings and exited.
python3 "$HERE/payload/configure-xbox.py" "$ES/es_systems.cfg" "$ES_STAGE/es_systems.cfg"
backup_once() {
    if [ -f "$1" ] && [ ! -e "$BACKUP/$2" ]; then cp "$1" "$BACKUP/$2"; fi
}
backup_once "$ES/es_systems.cfg" es_systems.cfg
backup_once "$ES/scripts/hakux-xbox.sh" hakux-xbox.sh
backup_once "$APP/run.sh" run.sh
backup_once "$APP/hakux-rg52.aarch64" hakux-rg52.aarch64
backup_once "$APP/display-session.sh" display-session.sh
backup_once "$APP/disc-container.sh" disc-container.sh

mkdir -p "$APP/licenses-rg52"
cp -R "$APP_STAGE/licenses/." "$APP/licenses-rg52/"
for name in hakux-rg52.aarch64 disc-container.sh display-session.sh run.sh; do
    mv "$APP_STAGE/$name" "$APP/$name"
done
mv "$ES_STAGE/hakux-xbox.sh" "$ES/scripts/hakux-xbox.sh"
mv "$ES_STAGE/es_systems.cfg" "$ES/es_systems.cfg"
sync
echo 'Installed hakuX. Open Xbox in EmulationStation.'
