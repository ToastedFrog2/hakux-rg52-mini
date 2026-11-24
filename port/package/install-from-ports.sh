#!/bin/bash
set -euo pipefail
ROM_CARD=/storage/roms
PACKAGE="$ROM_CARD/ports/hakux-rg52-install"
LOG="$ROM_CARD/hakuX-RG52-Install.log"
UNIT=hakux-rg52-install

# A second selection while the installer is queued or running changes nothing.
if systemctl is-active --quiet "$UNIT.timer" || systemctl is-active --quiet "$UNIT.service"; then
    exit 0
fi

exec >"$LOG" 2>&1
if [ ! -r "$PACKAGE/install.sh" ]; then
    echo 'Copy the ports/hakux-rg52-install folder from the ZIP to the ROM card.'
    exit 1
fi

# Return to the port runner first. A separate service then owns the install
# and can restart the frontend without interrupting its own work.
systemd-run --unit="$UNIT" --collect --on-active=2s --timer-property=AccuracySec=100ms \
    --timer-property=RemainAfterElapse=no \
    /bin/bash "$PACKAGE/install.sh" --from-ports
