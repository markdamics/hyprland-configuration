#!/usr/bin/env bash
# calc.sh — quick calculator in fuzzel. Type an expression, Enter shows the
# result (and copies it); keep typing to calculate again, Esc to close.
# Uses qalc if installed, otherwise Python with the math module (sqrt, pi, …).
set -uo pipefail

calc() {
    if command -v qalc >/dev/null; then
        qalc -t -- "$1" 2>&1
    else
        python3 -I -c '
import sys, math
ns = {k: getattr(math, k) for k in dir(math) if not k.startswith("_")}
ns.update(abs=abs, round=round, min=min, max=max)
expr = sys.argv[1].replace("^", "**")
try:
    print(eval(expr, {"__builtins__": {}}, ns))
except Exception as e:
    print("error:", e)
' "$1"
    fi
}

prompt='calc ❯ '
result=""
while true; do
    expr="$(printf '%s' "$result" | fuzzel --dmenu --prompt "$prompt" --lines 1)" || exit 0
    [[ -z "$expr" || "$expr" == "$result" ]] && exit 0
    result="$(calc "$expr")"
    printf '%s' "$result" | wl-copy
    prompt="$expr = "
done
