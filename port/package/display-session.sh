#!/bin/bash
# EmuELEC owns DRM through EmulationStation. Release it for a native port.
set -u
LOCK=/tmp/halo-hakux-display.lock
exec 9>"$LOCK"
flock -n 9 || { echo 'Another Halo/hakuX display session is running.' >&2; exit 1; }
SERVICES=()
for service in gmenu.service emustation.service; do
    if systemctl is-active --quiet "$service"; then
        SERVICES+=("$service")
        systemctl stop "$service"
    fi
done
CHILD=''
cleanup() {
    trap - EXIT
    if [ -n "$CHILD" ] && kill -0 "$CHILD" 2>/dev/null; then
        kill -TERM -- "-$CHILD" 2>/dev/null || :
        wait "$CHILD" 2>/dev/null || :
    fi
    for ((i=${#SERVICES[@]}-1;i>=0;i--)); do systemctl start "${SERVICES[i]}"; done
}
trap cleanup EXIT
trap 'exit 143' TERM INT HUP
python3 -c 'import os,sys; os.setsid(); os.execvp(sys.argv[1], sys.argv[1:])' "$@" &
CHILD=$!
wait "$CHILD"
RESULT=$?
CHILD=''
exit "$RESULT"
