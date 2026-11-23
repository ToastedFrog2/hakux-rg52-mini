#!/bin/bash
# RG52 Mini: stock Mali Vulkan display; existing Xbox HDD and settings.
set -u
APP=$(cd "$(dirname "$0")" && pwd) || exit 1
ROM="${1:-$APP/pgraph-tests.iso}"
[ -f "$ROM" ] || { printf 'Xbox image not found: %s\n' "$ROM" >&2; exit 2; }
cd "$APP" || exit 1
mkdir -p hdd cache-rg52 driver-cache-rg52
exec >log.txt 2>&1
echo 'hakuX RG52: Cortex-A53 / Mali-G52, direct Vulkan display'
date
export HAKUX_VULKAN_LIBRARY=/usr/lib/libvulkan.so.1
export SDL_AUDIODRIVER=alsa SDL_JOYSTICK_ALLOW_BACKGROUND_EVENTS=1 SDL_JOYSTICK_HIDAPI=0
export SDL_GAMECONTROLLERCONFIG_FILE=/storage/roms/ports/PortMaster/gamecontrollerdb.txt
export SDL_GAMECONTROLLERCONFIG='19000f6a706c61795f6a6f7973746900,play_joystick,a:b0,b:b1,x:b3,y:b2,back:b8,guide:b10,start:b9,leftstick:b11,rightstick:b12,leftshoulder:b4,rightshoulder:b5,dpup:b14,dpdown:b15,dpleft:b16,dpright:b17,leftx:a0,lefty:a1,rightx:a3,righty:a4,lefttrigger:a2,righttrigger:a5,platform:Linux,'
INPUT_FIX="$APP/libhakux_inputfix.so"
export HAKUX_NATIVE_BASE="$APP/cache-rg52" XDG_CACHE_HOME="$APP/driver-cache-rg52"
DEFAULT_SCALE=0.5
[ "$ROM" = "$APP/pgraph-tests.iso" ] && DEFAULT_SCALE=1
export HAKUX_RENDER_SCALE="${HAKUX_RENDER_SCALE:-$DEFAULT_SCALE}" NC_TIMEOUT="${NC_TIMEOUT:-0}"
export HAKUX_DYNRENDER=1
unset HAKUX_R36S_CACHED_READBACK
CPU_RESTORE=$(mktemp /tmp/hakux-rg52-cpu.XXXXXX) || exit 1
cleanup() {
    while read -r policy governor; do echo "$governor" > "$policy" 2>/dev/null || :; done < "$CPU_RESTORE"
    rm -f "$CPU_RESTORE"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP
for gov_file in /sys/devices/system/cpu/cpufreq/policy*/scaling_governor /sys/class/devfreq/*/governor; do
    [ -w "$gov_file" ] || continue
    governor=$(cat "$gov_file" 2>/dev/null || :)
    if echo performance > "$gov_file" 2>/dev/null; then echo "$gov_file $governor" >> "$CPU_RESTORE"; fi
done
rm -f relaunch.bin menu-restart
RESULT=0
while :; do
    if [ -r render-scale ] && [ "$ROM" != "$APP/pgraph-tests.iso" ]; then
        SCALE=$(cat render-scale)
        case "$SCALE" in 0.35|0.5|0.75|1) export HAKUX_RENDER_SCALE="$SCALE";; esac
    fi
    set -- "$ROM" "hdd=$APP/hdd"
    [ "$RESULT" = 10 ] && set -- "$@" relaunch
    if [ -f "$INPUT_FIX" ]; then
        LD_PRELOAD="$INPUT_FIX${LD_PRELOAD:+:$LD_PRELOAD}" ./hakux-rg52.aarch64 "$@"
    else
        ./hakux-rg52.aarch64 "$@"
    fi
    RESULT=$?
    if [ "$RESULT" = 10 ] && [ -f relaunch.bin ]; then continue; fi
    if [ "$RESULT" = 20 ] && [ -f menu-restart ]; then rm -f menu-restart; continue; fi
    break
done
printf 'Process exit code: %s\n' "$RESULT"
exit "$RESULT"
