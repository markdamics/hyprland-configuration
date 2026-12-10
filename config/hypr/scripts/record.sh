#!/usr/bin/env bash
# record.sh [region|screen] — toggle a screen recording.
# Run once to start (pick a region; Esc = whole screen), run again to stop.
# Saves to ~/Videos/Recordings. Uses wf-recorder, falls back to gpu-screen-recorder.
set -uo pipefail

dir="${XDG_VIDEOS_DIR:-$HOME/Videos}/Recordings"
mkdir -p "$dir"

# Already recording? → stop it.
for rec in wf-recorder gpu-screen-recorder; do
    if pgrep -x "$rec" >/dev/null; then
        pkill -INT -x "$rec"
        notify-send -i media-record "Recording saved" "${dir/#$HOME/\~}"
        exit 0
    fi
done

file="$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4"

if command -v wf-recorder >/dev/null; then
    geom=""
    if [[ "${1:-region}" == region ]]; then
        geom="$(slurp -d -b 2e344088 -c bf616aff -s bf616a22 -w 2)" || geom=""
    fi
    notify-send -t 1500 -i media-record "Recording…" "Press SUPER+SHIFT+R again to stop"
    if [[ -n "$geom" ]]; then
        wf-recorder -g "$geom" -f "$file" >/dev/null 2>&1 &
    else
        wf-recorder -f "$file" >/dev/null 2>&1 &
    fi
elif command -v gpu-screen-recorder >/dev/null; then
    mon="$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')"
    notify-send -t 1500 -i media-record "Recording ${mon}…" "Press SUPER+SHIFT+R again to stop"
    gpu-screen-recorder -w "$mon" -f 60 -o "$file" >/dev/null 2>&1 &
else
    notify-send -u critical "Screen recording" "No recorder installed.\nsudo zypper in wf-recorder"
    exit 1
fi
disown
