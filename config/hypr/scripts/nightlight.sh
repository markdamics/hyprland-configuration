#!/usr/bin/env bash
# 静 night light — toggle hyprsunset (warm 4500 K) on / off.
TEMP=${1:-4500}

if pgrep -x hyprsunset >/dev/null; then
    pkill -x hyprsunset
    notify-send -a osd -u low -t 1500 -i weather-clear "Night light  off"
else
    hyprsunset -t "$TEMP" >/dev/null 2>&1 &
    disown
    notify-send -a osd -u low -t 1500 -i weather-clear-night "Night light  ${TEMP}K"
fi
