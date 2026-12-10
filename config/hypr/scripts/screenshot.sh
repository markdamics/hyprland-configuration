#!/usr/bin/env bash
# screenshot.sh region|screen — saves to ~/Pictures/Screenshots and copies to clipboard
set -euo pipefail

dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

case "${1:-region}" in
    region)
        geom="$(slurp -d -b 2e344088 -c 88c0d0ff -s 88c0d022 -w 2)" || exit 0
        grim -g "$geom" "$file"
        ;;
    screen)
        grim "$file"
        ;;
    *)
        echo "usage: $0 region|screen" >&2; exit 1
        ;;
esac

wl-copy --type image/png < "$file"
notify-send -i "$file" "Screenshot saved" "${file/#$HOME/\~}  ·  copied to clipboard"
