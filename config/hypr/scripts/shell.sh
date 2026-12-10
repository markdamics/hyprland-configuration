#!/usr/bin/env bash
# 静 shell switcher — swap the desktop shell running on top of Hyprland.
#
#   shell.sh start            start the saved shell (used at login)
#   shell.sh menu             pick a shell with fuzzel        (SUPER+ALT+B)
#   shell.sh switch <name>    switch to a shell directly
#   shell.sh togglebar        hide / show the current bar     (SUPER+SHIFT+B)
#   shell.sh launcher         open the current shell's launcher (SUPER+R / SUPER+Space)
#   shell.sh current          print the active shell
#
# To add a shell: add its name to SHELLS, a label, and start_/stop_/bar_ functions.

SHELLS=(waybar dms)
declare -A LABEL=(
    [waybar]="Waybar classic   (waybar · mako · hyprpaper)"
    [dms]="DankMaterialShell (Quickshell)"
)
DEFAULT=waybar
# process that should own org.freedesktop.Notifications for each shell
declare -A NOTIFD=([waybar]=mako [dms]=qs)
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/hypr-shell"
LOG="${XDG_RUNTIME_DIR:-/tmp}"

run() { setsid -f "$@" >"$LOG/shell-$1.log" 2>&1 </dev/null; }

# wait (max ~3s) until no process matches, then force-kill leftovers
wait_gone() {
    for _ in {1..30}; do pgrep "$@" >/dev/null || return 0; sleep 0.1; done
    pkill -9 "$@"
}

# ── waybar classic ──────────────────────────────────────
start_waybar() { run hyprpaper; run waybar; run mako; }
stop_waybar()  {
    pkill -x waybar; pkill -x mako; pkill -x hyprpaper
    wait_gone -x waybar; wait_gone -x mako; wait_gone -x hyprpaper
}
alive_waybar() { pgrep -x waybar >/dev/null; }
bar_waybar()   { pkill -SIGUSR1 -x waybar; }   # SIGUSR1 = toggle visibility
launcher_waybar() { pkill -x fuzzel || fuzzel; }

# ── DankMaterialShell ───────────────────────────────────
start_dms() { run dms run; }
stop_dms()  { pgrep -x dms >/dev/null || return 0; dms kill >/dev/null 2>&1; pkill -x dms; wait_gone -x dms; wait_gone -f '^qs -p .*/dms-shell/'; }
alive_dms() { pgrep -x dms >/dev/null && pgrep -f '^qs -p .*/dms-shell/' >/dev/null; }
bar_dms()   { dms ipc call bar toggle index 0 >/dev/null; }
launcher_dms() { dms ipc call launcher toggle >/dev/null || fuzzel; }

# ────────────────────────────────────────────────────────
installed() { declare -F "installed_$1" >/dev/null && { "installed_$1"; return; }; return 0; }

current() { local s; s=$(cat "$STATE" 2>/dev/null); valid "$s" && echo "$s" || echo "$DEFAULT"; }
valid()   { local s; for s in "${SHELLS[@]}"; do [[ $s == "$1" ]] && return 0; done; return 1; }
notify()  { notify-send -a "Shell" -t 2500 "$@" 2>/dev/null; }

# process name that owns notifications right now (does NOT D-Bus-activate mako)
notif_owner() { busctl --user list --no-pager 2>/dev/null | awk '$1=="org.freedesktop.Notifications" && $2!="-" {print $3}'; }
wait_notif()  { for _ in {1..50}; do [[ $(notif_owner) == "$1" ]] && return 0; sleep 0.1; done; return 1; }

# Make sure shell $1 (not a D-Bus-activated mako) owns notifications before
# anything sends one. Retry once if something else grabbed the name first.
claim_notif() {
    local s=$1
    for _ in {1..30}; do "alive_$s" && break; sleep 0.1; done
    wait_notif "${NOTIFD[$s]}" && return 0
    pkill -x mako; wait_gone -x mako
    if [[ $s == waybar ]]; then run mako; else "stop_$s"; "start_$s"; fi
    wait_notif "${NOTIFD[$s]}"
}

switch_to() {
    local new=$1 s
    valid "$new" || { echo "unknown shell: $new (have: ${SHELLS[*]})" >&2; exit 1; }
    installed "$new" || { notify -u critical "Shell" "$new is not installed"; echo "$new is not installed" >&2; exit 1; }
    for s in "${SHELLS[@]}"; do "stop_$s"; done      # stop everything, not just the saved one
    mkdir -p "$(dirname "$STATE")"; echo "$new" >"$STATE"
    "start_$new"
    claim_notif "$new"
    if "alive_$new"; then
        notify "Shell" "Switched to $new"
    else
        notify -u critical "Shell" "$new failed to start, see $LOG/shell-*.log"
        exit 1
    fi
}

case "${1:-menu}" in
    start)     cur=$(current); installed "$cur" || cur=$DEFAULT; "alive_$cur" || { "start_$cur"; claim_notif "$cur"; } ;;
    switch)    switch_to "$2" ;;
    current)   current ;;
    togglebar) "bar_$(current)" ;;
    launcher)  "launcher_$(current)" ;;
    menu)
        cur=$(current); lines=""
        n=0
        for s in "${SHELLS[@]}"; do
            installed "$s" || continue; n=$((n+1))
            mark="  "; [[ $s == "$cur" ]] && mark="● "
            lines+="$mark${LABEL[$s]}"$'\n'
        done
        pick=$(printf '%s' "$lines" | fuzzel --dmenu --prompt 'shell ❯ ' --lines "$n" --width 48) || exit 0
        for s in "${SHELLS[@]}"; do
            [[ $pick == *"${LABEL[$s]}" ]] && { [[ $s == "$cur" ]] && alive_"$s" && exit 0; switch_to "$s"; exit; }
        done ;;
    *) sed -n '2,10p' "$0"; exit 1 ;;
esac
