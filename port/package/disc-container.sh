#!/bin/bash
# Keep the original >4 GiB ISO intact inside a read-only FAT32-sized container.
set -u
RUNNER=$1
shift
ROM=${1:-}
case "$ROM" in
    *.sqfs|*.SQFS) ;;
    *) exec /bin/bash "$RUNNER" "$@" ;;
esac
MOUNT=$(mktemp -d /tmp/hakux-emuelec-disc.XXXXXX) || exit 1
MOUNTED=0
cleanup() {
    if [ "$MOUNTED" = 1 ]; then umount "$MOUNT" || return; fi
    rmdir "$MOUNT"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP
mount -t squashfs -o loop,ro "$ROM" "$MOUNT" || exit 1
MOUNTED=1
shopt -s nullglob
IMAGES=("$MOUNT"/*.iso "$MOUNT"/*.ISO)
[ "${#IMAGES[@]}" = 1 ] || { echo 'Disc container must contain exactly one ISO.' >&2; exit 2; }
shift
/bin/bash "$RUNNER" "${IMAGES[0]}" "$@"
exit "$?"
