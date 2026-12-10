静  HYPRLAND SHORTCUTS                       (press q to close)
═══════════════════════════════════════════════════════════════

 APPS
   SUPER + Q / Return      Terminal (kitty)
   SUPER + R / Space       Launcher (DMS; fuzzel under Waybar)
   SUPER + E               File manager (yazi, keyboard)
   SUPER + ALT + E         File manager (Dolphin, mouse)
   SUPER + B               Browser (Firefox)
   SUPER + ALT + V         Neovim (in kitty)

 WINDOWS
   SUPER + C               Close window
   SUPER + T               Toggle floating
   SUPER + F               Maximize (keeps bar and gaps)
   SUPER + SHIFT + F       Fullscreen
   SUPER + P               Pseudo-tile
   SUPER + O               Pin floating window on all workspaces
   SUPER + J               Toggle split direction
   SUPER + arrows          Move focus (cycles windows when fullscreen)
   ALT + Tab               Cycle windows on this workspace
   SUPER + `               Jump back to previous window
   SUPER + SHIFT + arrows  Move window
   SUPER + left-drag       Move window with mouse
   SUPER + right-drag      Resize window with mouse
   SUPER + CTRL + arrows   Resize window (hold to repeat)
   SUPER + ALT + R         Resize mode: arrows / hjkl, Esc to leave
   SUPER + ALT + C         Centre floating window
   SUPER + ALT + O         Toggle glass / fully opaque
   SUPER + ALT + Return    Swap with master (master layout)
   SUPER + N               Minimize (hide window)
   SUPER + SHIFT + N       Show / hide minimized windows
   SUPER + CTRL + SHIFT + N  Restore focused minimized window here
   SUPER + SHIFT + X       Click a window to force-kill it

 GROUPS (TABS)
   SUPER + G               Make / dissolve a tabbed group
   SUPER + SHIFT + arrows  Move a window into / out of a group
   SUPER + CTRL + Tab      Next tab in group
   SUPER + CTRL + S-Tab    Previous tab in group

 WORKSPACES
   SUPER + 1…0             Go to workspace 1–10
   SUPER + SHIFT + 1…0     Send window to workspace 1–10
   SUPER + CTRL + 1…0      Send window there, stay here
   SUPER + Tab / S-Tab     Next / previous workspace
   SUPER + scroll          Cycle workspaces
   3-finger swipe          Cycle workspaces (touchpad)
   3-finger swipe up/down  Show / hide scratchpad (touchpad)
   SUPER + S               Toggle scratchpad
   SUPER + ALT + S         Send window to scratchpad

 MONITORS
   SUPER + ALT + ←/→       Focus other monitor
   SUPER + ALT + SHIFT+←/→ Move window to other monitor
   SUPER + ALT + CTRL+←/→  Move workspace to other monitor

 TOOLS
   SUPER + V               Clipboard history
   Print                   Open DMS capture toolbar
   SUPER + SHIFT + S       Screenshot a region → file + clipboard
   SHIFT + Print           Screenshot the whole screen
   SUPER + SHIFT + E       Annotate last screenshot (swappy)
   SUPER + SHIFT + R       Start / stop screen recording
   SUPER + SHIFT + T       OCR a region → clipboard
   SUPER + SHIFT + C       Colour picker → clipboard
   SUPER + .               Emoji picker
   SUPER + =               Calculator
   SUPER + W               Wallpaper picker (~/.config/hypr/wallpapers)
   SUPER + SHIFT + L       Night light on / off (hyprsunset 4500K)
   SUPER + SHIFT + V       Clear clipboard history
   SUPER + ALT + N         Dismiss all notifications
   SUPER + CTRL + N        Restore last notification
   SUPER + SHIFT + Space   Next keyboard layout
   SUPER + Z               Zen / game mode (press again to restore)
   SUPER + CTRL + R        Reload Hyprland config
   SUPER + SHIFT + B       Hide / show bar
   SUPER + ALT + B         Switch shell (Waybar / DMS)
   SUPER + SHIFT + H       This cheat-sheet

 SESSION
   SUPER + L               Lock screen
   SUPER + Escape          Power menu
   SUPER + M               Exit Hyprland

 WAYBAR CLICKS
   Logo                    Launcher
   Volume                  Mixer · right-click mutes
   Network                 KDE network settings · right-click nmtui
   Bluetooth               KDE Bluetooth settings
   Eye icon                Keep the screen awake
   Power icon              Power menu

 FILES
   ~/.config/hypr/hyprland.lua      main config  (live-reloads on save)
   ~/.config/hypr/hyprlock.conf     lock screen
   ~/.config/hypr/hypridle.conf     dim / lock / sleep timings
   ~/.config/hypr/hyprpaper.conf    wallpaper
   ~/.config/waybar/                bar layout + style
   ~/.config/fuzzel/fuzzel.ini      launcher
   ~/.config/mako/config            notifications  (makoctl reload)
   ~/.config/kitty/nord-zen.conf    terminal theme
