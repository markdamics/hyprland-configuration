#!/usr/bin/env bash
# set-wallpaper-file.sh — set any image as wallpaper (used by Dolphin's right-click menu).
# Saves it in hyprpaper.conf (survives re-login) and restarts hyprpaper, like wallpaper.sh.
set -uo pipefail

img="$(realpath -- "${1:?usage: set-wallpaper-file.sh IMAGE}")"
conf="$HOME/.config/hypr/hyprpaper.conf"
[[ -f "$img" ]] || { notify-send "Wallpaper" "Not a file: $img"; exit 1; }

esc="$(printf '%s' "$img" | sed 's/[\\&|]/\\&/g')"
sed -i "s|^\(\s*path\s*=\s*\).*|\1$esc|" "$conf"

pkill -x hyprpaper
while pgrep -x hyprpaper >/dev/null; do sleep 0.1; done
setsid -f hyprpaper >/dev/null 2>&1

notify-send -t 2000 -i "$img" "Wallpaper" "${img##*/}"
