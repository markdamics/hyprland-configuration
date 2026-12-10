-- ═══════════════════════════════════════════════════════════════════════
--   静  SHIZUKA — Nord Zen · Glass edition
--   Hyprland Lua config for openSUSE Tumbleweed (alongside KDE Plasma)
--
--   Palette (Nord)
--     night  #2e3440  #3b4252  #434c5e  #4c566a
--     snow   #d8dee9  #e5e9f0  #eceff4
--     frost  #8fbcbb  #88c0d0  #81a1c1  #5e81ac
--     aurora #bf616a  #d08770  #ebcb8b  #a3be8c  #b48ead
--
--   Wiki: https://wiki.hypr.land/configuring/
--   Shortcut cheat-sheet: SUPER + SHIFT + H  (~/.config/hypr/docs/shortcuts.md)
-- ═══════════════════════════════════════════════════════════════════════


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
-- Tip: run `hyprctl monitors` and replace "" with your output name
-- (e.g. "eDP-1") if you want to pin a specific mode or scale.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1.25",
})


---------------------
---- MY PROGRAMS ----
---------------------

local scripts     = "~/.config/hypr/scripts"
local terminal    = "kitty"
local fileManager = "dolphin"                       -- GUI file manager (SUPER+E)
local guiFileManager = "kitty --class yazi -e yazi" -- keyboard-driven (SUPER+ALT+E)
local menu        = scripts .. "/shell.sh launcher"   -- DMS launcher, or fuzzel under Waybar
local browser     = "flatpak run app.zen_browser.zen"   -- Zen is a Flatpak



-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

-- Cursor: Breeze ships with Plasma, so it is already installed.
hl.env("XCURSOR_THEME",   "breeze_cursors")
hl.env("XCURSOR_SIZE",    "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Qt apps (Dolphin, Kate, Okular…) use KDE's own theme engine, so whatever
-- colour scheme / icons you pick in Plasma System Settings also apply here.
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("QT_QPA_PLATFORM",      "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

-- Fixes Dolphin's empty "Open With" menu outside of Plasma.
hl.env("XDG_MENU_PREFIX", "plasma-")

-- Native Wayland for Firefox / Electron / SDL apps.
hl.env("MOZ_ENABLE_WAYLAND",     "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("GDK_BACKEND",            "wayland,x11,*")

-- Fractional scale (1.5x): let X11 apps render at native resolution instead of
-- being upscaled (blurry). GDK_SCALE keeps XWayland GTK apps a sane size.
hl.env("GDK_SCALE", "1")

-- NVIDIA users: uncomment these (and see https://wiki.hypr.land/nvidia/)
-- hl.env("LIBVA_DRIVER_NAME",         "nvidia")
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
-- hl.env("NVD_BACKEND",               "direct")


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/
hl.on("hyprland.start", function ()
    -- Polkit agent: prefer hyprpolkitagent, fall back to Plasma's agent.
    hl.exec_cmd(scripts .. "/polkit.sh")

    -- Make sure portals (screen sharing, file pickers) see this session.
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE QT_QPA_PLATFORMTHEME XDG_MENU_PREFIX")

    -- Desktop shell pieces
    -- Bar / notifications / wallpaper come from the chosen shell (Waybar or DankMaterialShell).
    -- SUPER+ALT+B switches; the choice is remembered in ~/.local/state/hypr-shell.
    hl.exec_cmd(scripts .. "/shell.sh start")
    hl.exec_cmd("hypridle")
    -- hl.exec_cmd(scripts .. "/nightlight.sh")   -- warm screen; SUPER+SHIFT+L toggles

    -- Clipboard history (text + images)
    hl.exec_cmd("wl-paste --type text  --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Refresh KDE's app database once so Dolphin "Open With" works.
    hl.exec_cmd("kbuildsycoca6 --noincremental >/dev/null 2>&1")
end)


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- hl.config({ ecosystem = { enforce_permissions = true } })
-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in  = 6,
        gaps_out = 5,

        border_size = 2,

        col = {
            -- Frost gradient on the focused window, quiet slate otherwise
            active_border   = { colors = {"rgba(88c0d0ee)", "rgba(81a1c1ee)", "rgba(b48eadee)"}, angle = 45 },
            inactive_border = "rgba(4c566a66)",
        },

        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 14,
        rounding_power = 2.4,   -- >2 gives softer "squircle" corners

        -- Glass: every window is slightly see-through; unfocused even more.
        -- Browsers / video / images are forced opaque in the rules below.
        active_opacity     = 0.92,
        inactive_opacity   = 0.84,
        fullscreen_opacity = 1.0,

        dim_inactive = true,
        dim_strength = 0.06,

        shadow = {
            enabled      = true,
            range        = 22,
            render_power = 3,
            color        = 0x88070b14,
            color_inactive = 0x55070b14,
        },

        blur = {
            enabled           = true,
            size              = 8,
            passes            = 2,   -- 3 is barely prettier but costs more GPU / battery
            noise             = 0.015,
            contrast          = 0.95,
            brightness        = 0.85,
            vibrancy          = 0.20,
            vibrancy_darkness = 0.25,
            popups            = true,
            new_optimizations = true,
            xray              = false,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Curves ---------------------------------------------------------------
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.curve("overshot",       { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.08}  } })

-- Springs: "easy" is calm, "bouncy" overshoots a little for the eye-candy feel
hl.curve("easy",   { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })
hl.curve("bouncy", { type = "spring", mass = 1, stiffness = 260,      damping = 19 })

-- Animations -----------------------------------------------------------
hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "bouncy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "bouncy",       style = "popin 80%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 85%" })
hl.animation({ leaf = "windowsMove",   enabled = true,  speed = 4.5,  spring = "easy" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "fadeDim",       enabled = true,  speed = 3.5,  bezier = "almostLinear" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "overshot",     style = "slide" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 3.5,  bezier = "easeOutQuint", style = "slidefade 12%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.5, bezier = "overshot",    style = "slidevert" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Slowly rotating gradient border. Looks great, but redraws constantly,
-- which costs some battery on a laptop. Uncomment to enable.
-- hl.animation({ leaf = "borderangle", enabled = true, speed = 80, bezier = "linear", style = "loop" })


-------------------
---- LAYOUTS ------
-------------------

hl.config({
    dwindle = {
        preserve_split = true,
        smart_split    = false,
    },
    master = {
        new_status = "master",
    },
    scrolling = {
        fullscreen_on_one_column = true,
    },
})


----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        focus_on_activate        = true,
        vrr                      = 0,     -- panel is fixed 60 Hz; set 1 on a VRR external monitor
        on_focus_under_fullscreen = 1,    -- newly focused window takes over fullscreen
    },
    binds = {
        movefocus_cycles_fullscreen = true,  -- SUPER+arrows cycle windows while fullscreen
    },
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
    xwayland = {
        force_zero_scaling = true,   -- crisp X11 apps at 1.5x (Steam, some Electron apps)
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",   -- e.g. "us,de" — SUPER+SHIFT+Space cycles them
        kb_variant = "",
        kb_model   = "",
        kb_options = "",   -- e.g. "caps:escape" to turn Caps Lock into Esc
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
        },
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- 3-finger swipe up / down: show / hide the scratchpad (same as SUPER+S)
hl.gesture({
    fingers        = 3,
    direction      = "vertical",
    action         = "special",
    workspace_name = "magic",
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

-- Apps
hl.bind(mainMod .. " + Q",       hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Return",  hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E",       hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + ALT + E", hl.dsp.exec_cmd(guiFileManager))
hl.bind(mainMod .. " + B",       hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + ALT + V", hl.dsp.exec_cmd("kitty --class nvim -e nvim"))   -- Neovim
hl.bind(mainMod .. " + R",       hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + Space",   hl.dsp.exec_cmd(menu))

-- Windows
hl.bind(mainMod .. " + C",         hl.dsp.window.close())
hl.bind(mainMod .. " + T",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + P",         hl.dsp.window.pseudo())
hl.bind(mainMod .. " + O",         hl.dsp.window.pin({ action = "toggle" }))
hl.bind(mainMod .. " + J",         hl.dsp.layout("togglesplit"))    -- dwindle only

-- Session
hl.bind(mainMod .. " + L",      hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("dms ipc call powermenu toggle"))
hl.bind(mainMod .. " + M",      hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd(scripts .. "/shell.sh togglebar"))   -- hide / show bar
hl.bind(mainMod .. " + ALT + B",   hl.dsp.exec_cmd(scripts .. "/shell.sh menu"))        -- switch shell (Waybar / DMS)

-- Clipboard history (fuzzy-searchable)
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("cliphist list | fuzzel --dmenu --prompt 'clipboard ❯ ' | cliphist decode | wl-copy"))

-- Screenshots → ~/Pictures/Screenshots and the clipboard
hl.bind("Print",                   hl.dsp.exec_cmd("dms ipc call screenCaptureToolbar toggle"))   -- DMS capture toolbar
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(scripts .. "/screenshot.sh region"))
hl.bind("SHIFT + Print",           hl.dsp.exec_cmd(scripts .. "/screenshot.sh screen"))

-- Cheat-sheet
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.exec_cmd("kitty --class cheatsheet sh -c 'less ~/.config/hypr/docs/shortcuts.md'"))

-- Move focus (arrows)
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Window switching (works while fullscreen too)
hl.bind("ALT + Tab",           hl.dsp.window.cycle_next())
hl.bind(mainMod .. " + grave", hl.dsp.focus({ last = true }))   -- previous window

-- Groups (tabbed windows)
hl.bind(mainMod .. " + G",                  hl.dsp.group.toggle())
hl.bind(mainMod .. " + CTRL + Tab",         hl.dsp.group.next())
hl.bind(mainMod .. " + CTRL + SHIFT + Tab", hl.dsp.group.prev())

-- Move windows (SHIFT + arrows)
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- Workspaces 1–10
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
    hl.bind(mainMod .. " + CTRL + " .. key,  hl.dsp.window.move({ workspace = i, follow = false }))  -- send, stay here
end

-- Scratchpad (special workspace)
hl.bind(mainMod .. " + S",          hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + ALT + S",    hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + Tab",        hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + Tab",hl.dsp.focus({ workspace = "e-1" }))

-- Move / resize with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Media & brightness keys (scripts/osd.sh shows a progress-bar bubble)
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd(scripts .. "/osd.sh vol-up"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd(scripts .. "/osd.sh vol-down"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd(scripts .. "/osd.sh vol-mute"),     { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd(scripts .. "/osd.sh mic-mute"),   { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(scripts .. "/osd.sh bright-up"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(scripts .. "/osd.sh bright-down"),                  { locked = true, repeating = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Resize from the keyboard (CTRL + arrows, hold to repeat)
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.window.resize({ x = -40, y = 0,   relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.resize({ x = 40,  y = 0,   relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true })

-- Resize mode: SUPER + ALT + R, then arrows / hjkl; Esc or Return to leave
hl.bind(mainMod .. " + ALT + R", function()
    hl.dispatch(hl.dsp.submap("resize"))
    hl.dispatch(hl.dsp.exec_cmd("notify-send -t 2000 'Resize mode' 'arrows / hjkl  ·  Esc to exit'"))
end)
hl.define_submap("resize", function()
    local step = 30
    for _, k in ipairs({ { "left", "h", -step, 0 }, { "right", "l", step, 0 },
                         { "up",   "k", 0, -step }, { "down",  "j", 0, step } }) do
        local d = hl.dsp.window.resize({ x = k[3], y = k[4], relative = true })
        hl.bind(k[1], d, { repeating = true })
        hl.bind(k[2], d, { repeating = true })
    end
    hl.bind("Escape", hl.dsp.submap("reset"))
    hl.bind("Return", hl.dsp.submap("reset"))
end)

-- "Minimize": stash windows in a hidden special workspace
hl.bind(mainMod .. " + N",         hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.workspace.toggle_special("minimized"))
-- Restore: send the focused minimized window back to the current regular workspace
hl.bind(mainMod .. " + CTRL + SHIFT + N", hl.dsp.window.move({ workspace = "e+0" }))

-- Multi-monitor: neighbour monitor left/right of the focused one (wraps around)
local function neighbour_monitor(step)
    local mons = hl.get_monitors()
    if #mons < 2 then return nil end
    table.sort(mons, function(a, b) return a.x < b.x end)
    local cur = 1
    for i, m in ipairs(mons) do
        if m.focused then cur = i end
    end
    return mons[((cur - 1 + step) % #mons) + 1].name
end

for dir, step in pairs({ left = -1, right = 1 }) do
    -- focus the other monitor
    hl.bind(mainMod .. " + ALT + " .. dir, function()
        local m = neighbour_monitor(step)
        if m then hl.dispatch(hl.dsp.focus({ monitor = m })) end
    end)
    -- send the window there (and follow it)
    hl.bind(mainMod .. " + ALT + SHIFT + " .. dir, function()
        local m = neighbour_monitor(step)
        if m then hl.dispatch(hl.dsp.window.move({ monitor = m, follow = true })) end
    end)
    -- send the whole workspace there
    hl.bind(mainMod .. " + ALT + CTRL + " .. dir, function()
        local m = neighbour_monitor(step)
        if m then hl.dispatch(hl.dsp.workspace.move({ monitor = m })) end
    end)
end

-- Utilities
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a"))                    -- colour picker → clipboard
hl.bind(mainMod .. " + period",    hl.dsp.exec_cmd(scripts .. "/emoji.sh"))             -- emoji picker
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd(scripts .. "/record.sh region"))     -- start / stop recording
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd(scripts .. "/ocr.sh"))               -- OCR a region → clipboard
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.exec_cmd("hyprctl kill"))                     -- click a window to force-kill
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("cliphist wipe && notify-send -t 1500 'Clipboard history cleared'"))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd(scripts .. "/edit-screenshot.sh"))   -- annotate last screenshot
hl.bind(mainMod .. " + equal",     hl.dsp.exec_cmd(scripts .. "/calc.sh"))              -- calculator
hl.bind(mainMod .. " + W",         hl.dsp.exec_cmd("dms ipc call wallpaperCarousel toggle")) -- wallpaper carousel (DMS plugin)
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd(scripts .. "/nightlight.sh"))        -- night light on / off

-- Layout & visuals
hl.bind(mainMod .. " + ALT + C",      hl.dsp.window.center())                -- centre floating window
hl.bind(mainMod .. " + ALT + Return", hl.dsp.layout("swapwithmaster"))       -- master layout only
hl.bind(mainMod .. " + ALT + O",      hl.dsp.window.tag({ tag = "opaque" })) -- toggle opacity (see rule "opaque-toggle")

-- Zen / game mode: no gaps, borders, blur, shadows, animations or glass.
-- Press again to restore (reloads the config).
local zen = false
hl.bind(mainMod .. " + Z", function()
    zen = not zen
    if zen then
        hl.config({
            general     = { gaps_in = 0, gaps_out = 0, border_size = 0 },
            decoration  = {
                rounding = 0, dim_inactive = false,
                active_opacity = 1.0, inactive_opacity = 1.0,
                shadow = { enabled = false }, blur = { enabled = false },
            },
            animations  = { enabled = false },
        })
        hl.dispatch(hl.dsp.exec_cmd("notify-send -t 1500 'Zen mode on'"))
    else
        hl.dispatch(hl.dsp.reload_config())
    end
end)

-- Quality of life
hl.bind(mainMod .. " + CTRL + R",      hl.dsp.reload_config())
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.exec_cmd("hyprctl switchxkblayout all next"))  -- needs >1 kb_layout
hl.bind(mainMod .. " + ALT + N",       hl.dsp.exec_cmd("makoctl dismiss -a"))                -- clear notifications
hl.bind(mainMod .. " + CTRL + N",      hl.dsp.exec_cmd("makoctl restore"))                   -- bring last one back


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/
-- Rules are evaluated top to bottom. Find a window's class with:
--   hyprctl clients | grep class

hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Don't let the screen sleep while something is fullscreen (videos, games)
hl.window_rule({
    name  = "idle-inhibit-fullscreen",
    match = { class = ".*" },
    idle_inhibit = "fullscreen",
})

-- Keep content-heavy apps fully opaque (glass on video looks bad)
hl.window_rule({
    name  = "opaque-media",
    match = { class = "^(app.zen_browser.zen|zen|zen-browser|firefox|org.mozilla.firefox|chromium.*|google-chrome|brave-browser|mpv|vlc|org.kde.gwenview|org.kde.okular|org.kde.kdenlive|gimp.*|org.inkscape.Inkscape|com.obsproject.Studio|steam|steam_app_.*|krita)$" },
    opacity = "1.0 override 1.0 override",
})

-- Terminal: kitty already has its own translucent background, so don't
-- stack Hyprland's opacity on top of it (keeps text crisp).
hl.window_rule({
    name  = "kitty-crisp",
    match = { class = "^(kitty)$" },
    opacity = "1.0 override 0.95 override",
})

-- Small utility windows float, centred
hl.window_rule({
    name  = "float-utilities",
    match = { class = "^(org.pulseaudio.pavucontrol|pavucontrol|nm-connection-editor|blueman-manager|org.kde.kcalc|org.kde.ark|xdg-desktop-portal-gtk|org.freedesktop.impl.portal.desktop.kde|hyprpolkitagent|org.kde.polkit-kde-authentication-agent-1|kcmshell6|org.kde.kcmshell6|cheatsheet)$" },
    float  = true,
    center = true,
    size   = { 900, 600 },
})

-- Dolphin's small dialogs (properties, copy/move progress, overwrite prompts)
-- float centred instead of tiling next to the main window.
hl.window_rule({
    name  = "dolphin-dialogs",
    match = { class = "^(org.kde.dolphin)$", title = "^(Properties for .*|.* Properties|File Already Exists|Folder Already Exists|Copying.*|Moving.*|Deleting.*|Progress Dialog|Delete Permanently.*|Create New .*|New Folder.*|Rename.*)$" },
    float  = true,
    center = true,
})

-- Picture-in-picture: small, pinned, bottom-right
hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture-in-Picture|Bild im Bild)$" },
    float = true,
    pin   = true,
    size  = { 480, 270 },
    move  = "monitor_w-500 monitor_h-300",
})

-- hyprland-run helper
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})

-- SUPER + ALT + O tags a window "opaque"; this rule (last, so it wins) drops the glass.
hl.window_rule({
    name  = "opaque-toggle",
    match = { tag = "opaque" },
    opacity = "1.0 override 1.0 override",
})


----------------------
---- LAYER RULES -----
----------------------

-- Frosted glass behind the bar, launcher and notifications.
-- ignore_alpha keeps fully transparent areas (gaps, rounded corners) clean.
hl.layer_rule({ name = "blur-waybar",        match = { namespace = "waybar" },        blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ name = "blur-launcher",      match = { namespace = "launcher" },      blur = true, ignore_alpha = 0.2, dim_around = true })
hl.layer_rule({ name = "blur-notifications", match = { namespace = "notifications" }, blur = true, ignore_alpha = 0.2 })

-- DMS Include Configs
require("dms.windowrules")
require("dms.colors")   -- border/group colors from DMS matugen (overrides the Nord gradient above)
require("dms.binds")
require("dms.binds-user")
require("dms.cursor")
require("dms.layout")
require("dms.input")
