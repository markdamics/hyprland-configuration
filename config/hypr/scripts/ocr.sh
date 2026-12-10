#!/usr/bin/env bash
# ocr.sh — select a screen region, recognise its text, copy it to the clipboard.
set -uo pipefail

if ! command -v tesseract >/dev/null; then
    notify-send -u critical "OCR" "tesseract is not installed.\nsudo zypper in tesseract-ocr tesseract-ocr-traineddata-eng"
    exit 1
fi

geom="$(slurp -d -b 2e344088 -c a3be8cff -s a3be8c22 -w 2)" || exit 0
text="$(grim -g "$geom" - | tesseract - - 2>/dev/null)"

if [[ -z "${text//[[:space:]]/}" ]]; then
    notify-send "OCR" "No text found"
    exit 0
fi

printf '%s' "$text" | wl-copy
notify-send "Text copied" "$(printf '%s' "$text" | head -c 200)"
