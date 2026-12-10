#!/usr/bin/env bash
# emoji.sh — fuzzy emoji picker (fuzzel), copies the pick to the clipboard.
# The emoji list is built once from Python's Unicode database and cached.
set -uo pipefail

cache="${XDG_CACHE_HOME:-$HOME/.cache}/hypr-emoji.txt"

if [[ ! -s "$cache" ]]; then
    mkdir -p "$(dirname "$cache")"
    python3 -I - "$cache" <<'EOF'
import sys, unicodedata
ranges = [(0x1F300, 0x1F5FF), (0x1F600, 0x1F64F), (0x1F680, 0x1F6FF),
          (0x1F900, 0x1F9FF), (0x1FA70, 0x1FAFF), (0x2600, 0x26FF),
          (0x2700, 0x27BF), (0x1F1E6, 0x1F1FF)]
with open(sys.argv[1], "w", encoding="utf-8") as f:
    for lo, hi in ranges:
        for cp in range(lo, hi + 1):
            name = unicodedata.name(chr(cp), "")
            if name:
                f.write(f"{chr(cp)}  {name.lower()}\n")
EOF
fi

pick="$(fuzzel --dmenu --prompt 'emoji ❯ ' < "$cache")" || exit 0
emoji="${pick%%  *}"
printf '%s' "$emoji" | wl-copy
# Type it straight into the focused window too, if wtype is available.
command -v wtype >/dev/null && wtype "$emoji"
notify-send -t 1500 "$emoji copied"
