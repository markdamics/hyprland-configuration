import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    // ---- rules (kept inline: QML caches imported .js files across plugin reloads) ----
    // Rules are checked top to bottom; the first match wins.
    // type: "exact" | "contains" | "regex"   (matched against the window class / appId)
    //       "process"                        (regex matched against the program running in
    //                                          the terminal, e.g. nvim, claude; always checked
    //                                          before the class rules)
    readonly property var defaultRules: [
        { type: "process",  pattern: "^claude$",              label: "Claude Code" },
        { type: "process",  pattern: "^n?vim?$",              label: "Neovim" },
        { type: "process",  pattern: "^(btop|htop|top)$",     label: "Monitor" },
        { type: "process",  pattern: "^yazi$",                label: "Yazi" },
        { type: "process",  pattern: "^lazygit$",             label: "Lazygit" },
        { type: "process",  pattern: "^ssh$",                 label: "SSH" },
        { type: "process",  pattern: "^(python3?|ipython)$",  label: "Python" },
        { type: "process",  pattern: "^cava$",                label: "Cava" },
        { type: "regex",    pattern: "^(kitty|org\\.kde\\.konsole|konsole|foot|Alacritty|com\\.mitchellh\\.ghostty|wezterm|org\\.wezfurlong\\.wezterm)$", label: "Terminal" },
        { type: "contains", pattern: "zen",             label: "Zen" },
        { type: "regex",    pattern: "^(firefox|chromium|google-chrome|vivaldi.*|brave-browser)$", label: "Browser" },
        { type: "exact",    pattern: "org.kde.dolphin", label: "Dolphin" },
        { type: "regex",    pattern: "^(code|Code|code-oss|jetbrains-.*|nvim|org\\.kde\\.kate)$", label: "Editor" },
        { type: "regex",    pattern: "(discord|vesktop|vencord)", label: "Chat" }
    ]

    function matches(rule, appId) {
        if (!rule || !rule.pattern)
            return false;
        var type = (rule.type || "contains").toLowerCase();
        try {
            if (type === "exact")
                return appId === rule.pattern || appId.toLowerCase() === rule.pattern.toLowerCase();
            if (type === "regex")
                return new RegExp(rule.pattern, "i").test(appId);
            return appId.toLowerCase().indexOf(rule.pattern.toLowerCase()) !== -1;
        } catch (e) {
            return false; // invalid regex: skip rule
        }
    }

    readonly property var shells: ["zsh", "bash", "fish", "sh", "dash", "nu", "xonsh", "tmux", "zellij"]

    function isShell(proc) {
        return !proc || shells.indexOf(proc) !== -1;
    }

    // fallback: "generic" | "name" | "none"
    // proc: foreground program in the terminal ("" if none / not a terminal)
    // unknownProcAsName: show the raw program name when no process rule matches it
    function typeLabel(appId, rules, desktopEntry, fallback, proc, unknownProcAsName) {
        if (!appId)
            return "";
        var list = (rules && rules.length) ? rules : defaultRules;
        var i;
        if (proc && !isShell(proc)) {
            for (i = 0; i < list.length; i++) {
                var r = list[i];
                if ((r.type || "").toLowerCase() !== "process" || !r.pattern)
                    continue;
                try {
                    if (new RegExp(r.pattern, "i").test(proc))
                        return r.label || "";
                } catch (e) {}
            }
            if (unknownProcAsName)
                return proc;
        }
        for (i = 0; i < list.length; i++) {
            if ((list[i].type || "").toLowerCase() === "process")
                continue;
            if (matches(list[i], appId))
                return list[i].label || "";
        }
        if (fallback === "none")
            return "";
        if (fallback === "generic" && desktopEntry && desktopEntry.genericName)
            return desktopEntry.genericName;
        if (desktopEntry && desktopEntry.name)
            return desktopEntry.name;
        return appId;
    }

    // Strip a trailing " - App Name" / " — App Name" from the title.
    function cleanTitle(title, desktopEntry) {
        if (!title)
            return "";
        var name = desktopEntry && desktopEntry.name ? desktopEntry.name : "";
        var names = [name, "Mozilla Firefox", "Zen Browser", "Zen", "Dolphin", "Konsole"];
        for (var i = 0; i < names.length; i++) {
            var n = names[i];
            if (!n || title === n)
                continue;
            var re = new RegExp("\\s+[-—–]\\s+" + n.replace(/[.*+?^${}()|[\]\\]/g, "\\$&") + "$");
            if (re.test(title))
                return title.replace(re, "");
        }
        return title;
    }

    // ---- settings ----
    readonly property var rules: (pluginData.rules && pluginData.rules.length) ? pluginData.rules : defaultRules
    readonly property string fallback: pluginData.fallback ?? "generic"
    readonly property string separator: pluginData.separator ?? ": "
    readonly property bool showIcon: pluginData.showIcon ?? true
    readonly property bool showTitle: pluginData.showTitle ?? true
    readonly property int maxTitleWidth: parseInt(pluginData.maxTitleWidth ?? 360) || 360

    // ---- state ----
    property var activeWindow: null
    property var activeDesktopEntry: null
    readonly property string screenName: parentScreen?.name ?? ""
    readonly property Toplevel managerActiveToplevel: ToplevelManager.activeToplevel

    readonly property bool unknownProcAsName: pluginData.unknownProcAsName ?? false
    readonly property string terminalClasses: pluginData.terminalClasses ?? "^(kitty|org\\.kde\\.konsole|konsole|foot|footclient|Alacritty|com\\.mitchellh\\.ghostty|wezterm|org\\.wezfurlong\\.wezterm|xterm)$"

    // ---- foreground program detection (terminals only) ----
    property string foregroundProc: ""
    readonly property bool isTerminal: {
        if (!activeWindow || !activeWindow.appId)
            return false;
        try {
            return new RegExp(terminalClasses, "i").test(activeWindow.appId);
        } catch (e) {
            return false;
        }
    }

    // For each direct child of the terminal that owns a pty (the shell), read the
    // tty's foreground process group (field 8 of /proc/PID/stat) and print its name.
    readonly property string probeScript: "for c in $(ps --ppid \"$1\" -o pid=,tty= | awk '$2 ~ /^pts/ {print $1}'); do "
        + "tp=$(sed 's/.*) //' /proc/$c/stat 2>/dev/null | cut -d' ' -f6); "
        + "[ -n \"$tp\" ] && [ \"$tp\" -gt 0 ] && cat /proc/$tp/comm 2>/dev/null; done | tail -n1"

    readonly property string probeId: "typedFocusedWindow.probe." + Math.random().toString(36).slice(2)

    function probeForeground() {
        if (!isTerminal || !hasWindow) {
            foregroundProc = "";
            return;
        }
        const pid = CompositorService.windowPid(activeWindow);
        if (!pid) {
            foregroundProc = "";
            return;
        }
        const win = activeWindow;
        Proc.runCommand(probeId, ["sh", "-c", probeScript, "probe", String(pid)], (output, exitCode) => {
            if (!root || win !== root.activeWindow)
                return;
            root.foregroundProc = exitCode === 0 ? String(output).trim() : "";
        }, 100);
    }

    Timer {
        interval: 1500
        repeat: true
        running: root.isTerminal && root.hasWindow
        onTriggered: root.probeForeground()
    }

    readonly property string currentTitle: activeWindow?.title ?? ""
    onCurrentTitleChanged: probeForeground()
    onIsTerminalChanged: probeForeground()

    readonly property string typeText: {
        if (!activeWindow || !activeWindow.appId)
            return "";
        return typeLabel(activeWindow.appId, rules, activeDesktopEntry, fallback, isTerminal ? foregroundProc : "", unknownProcAsName);
    }
    readonly property bool labelOnly: isTerminal && /^n?vim?$/.test(foregroundProc)
    readonly property string titleText: showTitle && !labelOnly && activeWindow ? cleanTitle(activeWindow.title || "", activeDesktopEntry) : ""

    readonly property bool hasWindow: {
        CompositorService.windowStateRevision;
        if (!activeWindow || !(activeWindow.title || activeWindow.appId))
            return false;
        if (CompositorService.windowOnActiveWorkspace(screenName, activeWindow, false))
            return true;
        // Windows on Hyprland special workspaces (scratchpads, special:minimized…)
        // don't count as "on the active workspace", but they are visible when focused.
        return activeWindow === managerActiveToplevel && onThisScreen(activeWindow);
    }

    function onThisScreen(toplevel) {
        const screens = toplevel?.screens ?? [];
        if (!parentScreen || !screens.length)
            return true;
        for (let i = 0; i < screens.length; i++)
            if (screens[i]?.name === parentScreen.name)
                return true;
        return false;
    }

    onHasWindowChanged: setVisibilityOverride(hasWindow)

    function updateActiveWindow() {
        activeWindow = CompositorService.activeWindowForScreen(parentScreen ? parentScreen.name : null, activeWindow, false);
    }

    function updateDesktopEntry() {
        if (activeWindow && activeWindow.appId)
            activeDesktopEntry = DesktopEntries.heuristicLookup(Paths.moddedAppId(activeWindow.appId));
        else
            activeDesktopEntry = null;
    }

    Component.onCompleted: {
        updateActiveWindow();
        updateDesktopEntry();
        setVisibilityOverride(hasWindow);
    }
    onManagerActiveToplevelChanged: updateActiveWindow()
    onActiveWindowChanged: {
        updateDesktopEntry();
        foregroundProc = "";
        probeForeground();
    }
    onParentScreenChanged: updateActiveWindow()

    Connections {
        target: CompositorService
        function onToplevelsChanged() { root.updateActiveWindow(); }
        function onWorkspaceStateChanged() { root.updateActiveWindow(); }
    }

    Connections {
        target: DesktopEntries
        function onApplicationsChanged() { root.updateDesktopEntry(); }
    }

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingS

            IconImage {
                id: icon
                width: root.iconSizeLarge
                height: root.iconSizeLarge
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showIcon && status === Image.Ready
                source: root.activeWindow && root.activeWindow.appId ? Paths.getAppIcon(root.activeWindow.appId, root.activeDesktopEntry) : ""
                smooth: true
                mipmap: true
                asynchronous: true
            }

            StyledText {
                id: typeLabel
                anchors.verticalCenter: parent.verticalCenter
                visible: text !== ""
                text: root.typeText ? root.typeText + (root.titleText ? root.separator.replace(/\s+$/, "") : "") : ""
                font.pixelSize: root.textSize
                font.weight: Font.DemiBold
                color: Theme.primary
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                visible: text !== ""
                text: root.titleText
                font.pixelSize: root.textSize
                color: Theme.surfaceText
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
                width: Math.min(implicitWidth, root.maxTitleWidth)
            }
        }
    }

    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXS

            IconImage {
                width: root.iconSizeLarge
                height: root.iconSizeLarge
                anchors.horizontalCenter: parent.horizontalCenter
                visible: status === Image.Ready
                source: root.activeWindow && root.activeWindow.appId ? Paths.getAppIcon(root.activeWindow.appId, root.activeDesktopEntry) : ""
                smooth: true
                mipmap: true
                asynchronous: true
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.typeText ? root.typeText.charAt(0).toUpperCase() : ""
                font.pixelSize: root.textSize
                color: Theme.primary
            }
        }
    }
}
