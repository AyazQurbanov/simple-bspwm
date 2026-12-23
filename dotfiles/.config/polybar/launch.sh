#!/usr/bin/env bash
# Launch one flat 24px Polybar per connected monitor (auto-detects battery)
set -euo pipefail

if ! command -v polybar >/dev/null 2>&1; then
    exit 0
fi

# Stop existing bar instances cleanly
polybar-msg cmd quit >/dev/null 2>&1 || pkill -x polybar >/dev/null 2>&1 || true

# Bounded wait (max ~2s) for previous instances to exit
for _ in $(seq 1 20); do
    pgrep -u "$UID" -x polybar >/dev/null 2>&1 || break
    sleep 0.1
done

# Auto-detect laptop battery & AC adapter so desktop PCs stay clean (<= 5 modules)
BAT_DEV=""
ADP_DEV=""
for p in /sys/class/power_supply/BAT*; do
    [ -e "$p" ] && { BAT_DEV="$(basename "$p")"; break; }
done
for p in /sys/class/power_supply/AC* /sys/class/power_supply/ADP*; do
    [ -e "$p" ] && { ADP_DEV="$(basename "$p")"; break; }
done

if [ -n "$BAT_DEV" ]; then
    export POLYBAR_BATTERY="$BAT_DEV"
    export POLYBAR_ADAPTER="${ADP_DEV:-AC}"
    export POLYBAR_MODULES_RIGHT="xkeyboard pulseaudio battery date time"
else
    export POLYBAR_MODULES_RIGHT="xkeyboard pulseaudio date time"
fi

# Launch on every connected xrandr output
if command -v xrandr >/dev/null 2>&1; then
    mapfile -t MONITORS < <(xrandr --query 2>/dev/null | awk '/ connected/{print $1}')
else
    MONITORS=()
fi

if [ "${#MONITORS[@]}" -gt 0 ]; then
    for m in "${MONITORS[@]}"; do
        MONITOR="$m" polybar --reload main -c "$HOME/.config/polybar/config.ini" \
            >"/tmp/polybar-${m}.log" 2>&1 &
    done
else
    polybar --reload main -c "$HOME/.config/polybar/config.ini" \
        >"/tmp/polybar.log" 2>&1 &
fi
