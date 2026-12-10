#!/usr/bin/env bash
# wallpaper.sh — pick a wallpaper from ~/.config/hypr/wallpapers with fuzzel.
# Saves the choice in hyprpaper.conf (so it survives re-login) and restarts hyprpaper.
set -uo pipefail

dir="$HOME/.config/hypr/wallpapers"
conf="$HOME/.config/hypr/hyprpaper.conf"
random="  random"

mapfile -t walls < <(find "$dir" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
    -printf '%f\n' | sort)

if (( ${#walls[@]} == 0 )); then
    notify-send "Wallpaper" "No images in ${dir/#$HOME/\~}"
    exit 0
fi

current="$(sed -n 's/^\s*path\s*=\s*//p' "$conf" | head -n1)"
current="${current##*/}"

choice="$(printf '%s\n' "$random" "${walls[@]}" \
    | fuzzel --dmenu --prompt "wallpaper ❯ " --placeholder "now: $current")" || exit 0

if [[ "$choice" == "$random" ]]; then
    choice="${walls[RANDOM % ${#walls[@]}]}"
fi
[[ -f "$dir/$choice" ]] || exit 1

# Rewrite the path line (escape characters special to sed's replacement).
new="~/.config/hypr/wallpapers/$choice"
esc="$(printf '%s' "$new" | sed 's/[\\&|]/\\&/g')"
sed -i "s|^\(\s*path\s*=\s*\).*|\1$esc|" "$conf"

pkill -x hyprpaper
while pgrep -x hyprpaper >/dev/null; do sleep 0.1; done
setsid -f hyprpaper >/dev/null 2>&1

notify-send -t 2000 -i "$dir/$choice" "Wallpaper" "$choice"
