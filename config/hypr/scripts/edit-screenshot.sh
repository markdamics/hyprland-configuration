#!/usr/bin/env bash
# edit-screenshot.sh — open the most recent screenshot in swappy (annotate / crop).
set -uo pipefail

dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
last="$(ls -t "$dir"/*.png 2>/dev/null | head -n1)"

if [[ -z "$last" ]]; then
    notify-send "Edit screenshot" "No screenshots in ${dir/#$HOME/\~} yet"
    exit 0
fi

if command -v swappy >/dev/null; then
    swappy -f "$last"
elif command -v satty >/dev/null; then
    satty --filename "$last"
else
    notify-send -u critical "Edit screenshot" "Install an editor: sudo zypper in swappy"
fi
