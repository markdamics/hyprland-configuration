#!/usr/bin/env bash
# Start the first polkit agent found. hyprpolkitagent is preferred,
# Plasma's agent is the fallback (it is already installed with KDE).
for agent in \
    /usr/libexec/hyprpolkitagent \
    /usr/lib/hyprpolkitagent/hyprpolkitagent \
    /usr/lib/hyprpolkitagent \
    /usr/lib64/libexec/hyprpolkitagent \
    /usr/libexec/polkit-kde-authentication-agent-1 \
    /usr/lib/polkit-kde-authentication-agent-1 \
    /usr/lib64/libexec/polkit-kde-authentication-agent-1
do
    if [ -f "$agent" ] && [ -x "$agent" ]; then
        exec "$agent"
    fi
done
notify-send -u critical "Polkit" "No polkit agent found — password prompts will not work. Install hyprpolkitagent."
