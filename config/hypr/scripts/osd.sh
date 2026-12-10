#!/usr/bin/env bash
# 静 OSD — volume / mic / brightness with a progress bar in mako.
# Usage: osd.sh vol-up | vol-down | vol-mute | mic-mute | bright-up | bright-down
# Every call replaces the previous OSD bubble instead of stacking new ones.

osd() {  # osd <icon> <title> <value 0-100 or empty>
    local hint=()
    [ -n "$3" ] && hint=(-h "int:value:$3")
    notify-send -a osd -u low -t 1200 -i "$1" \
        -h string:x-canonical-private-synchronous:osd "${hint[@]}" "$2"
}

volume() {
    local out vol
    out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)          # "Volume: 0.45 [MUTED]"
    vol=$(awk '{printf "%d", $2 * 100 + 0.5}' <<<"$out")
    if [[ $out == *MUTED* ]]; then
        osd audio-volume-muted "Volume  muted" "$vol"
    elif (( vol < 34 )); then osd audio-volume-low    "Volume  $vol%" "$vol"
    elif (( vol < 67 )); then osd audio-volume-medium "Volume  $vol%" "$vol"
    else                      osd audio-volume-high   "Volume  $vol%" "$vol"
    fi
}

brightness() {
    local pct
    pct=$(brightnessctl -m | cut -d, -f4 | tr -d '%')
    osd display-brightness "Brightness  $pct%" "$pct"
}

case "$1" in
    vol-up)      wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+; volume ;;
    vol-down)    wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-;      volume ;;
    vol-mute)    wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle;     volume ;;
    mic-mute)
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
        if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then
            osd microphone-sensitivity-muted "Microphone  muted" ""
        else
            osd audio-input-microphone "Microphone  on" ""
        fi ;;
    bright-up)   brightnessctl -q -e4 -n2 set 5%+; brightness ;;
    bright-down) brightnessctl -q -e4 -n2 set 5%-; brightness ;;
    *) echo "usage: $0 vol-up|vol-down|vol-mute|mic-mute|bright-up|bright-down" >&2; exit 1 ;;
esac
