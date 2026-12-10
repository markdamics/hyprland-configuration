#!/usr/bin/env bash
# Install these dotfiles by symlinking them into $HOME.
#
#   ./install.sh            symlink config/* -> ~/.config, home/* -> ~
#   ./install.sh --copy     copy instead of symlink
#   ./install.sh --etc      also install etc/greetd (needs sudo)
#   ./install.sh --plugins  also (re)install DMS plugins from plugins.lock.json
#
# Anything that already exists is moved to <name>.bak-<timestamp> first.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE=link ETC=0 PLUGINS=0
for a in "$@"; do
    case "$a" in
        --copy) MODE=copy ;;
        --etc) ETC=1 ;;
        --plugins) PLUGINS=1 ;;
        -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
        *) echo "unknown option: $a" >&2; exit 1 ;;
    esac
done
TS="$(date +%Y%m%d-%H%M%S)"

place() { # place <src> <dst>
    local src="$1" dst="$2"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        echo "ok      $dst"; return
    fi
    mkdir -p "$(dirname "$dst")"
    if [[ -e "$dst" || -L "$dst" ]]; then
        mv "$dst" "$dst.bak-$TS"; echo "backup  $dst -> $dst.bak-$TS"
    fi
    if [[ $MODE == link ]]; then ln -s "$src" "$dst"; else cp -a "$src" "$dst"; fi
    echo "$MODE    $dst"
}

# ~/.config: one symlink per top-level folder/file
for item in "$REPO"/config/*; do
    place "$item" "$HOME/.config/$(basename "$item")"
done

# Files directly in $HOME
place "$REPO/home/.zshrc" "$HOME/.zshrc"
place "$REPO/home/.oh-my-zsh/custom/plugins/starship" "$HOME/.oh-my-zsh/custom/plugins/starship"

chmod +x "$REPO"/config/hypr/scripts/*.sh

if (( ETC )); then
    for f in "$REPO"/etc/greetd/*; do
        sudo install -Dm644 "$f" "/etc/greetd/$(basename "$f")"
        echo "install /etc/greetd/$(basename "$f")"
    done
fi

if (( PLUGINS )); then
    command -v jq >/dev/null || { echo "jq is required for --plugins" >&2; exit 1; }
    dest="$REPO/config/dms/plugins"   # git-ignored, see .gitignore
    jq -r '.plugins | to_entries[] | [.key, .value.repo, .value.commit, (.value.path // "")] | @tsv' \
        "$REPO/config/dms/plugins.lock.json" |
    while IFS=$'\t' read -r name repo commit sub; do
        tmp="$(mktemp -d)"
        git clone -q "$repo" "$tmp" && git -C "$tmp" checkout -q "$commit"
        rm -rf "${dest:?}/$name"; mkdir -p "$dest"
        cp -a "$tmp/${sub:-.}" "$dest/$name"; rm -rf "$dest/$name/.git" "$tmp"
        echo "plugin  $name @ ${commit:0:7}"
    done
fi

echo "Done. Reload Hyprland with SUPER+CTRL+R (or log out and back in)."
