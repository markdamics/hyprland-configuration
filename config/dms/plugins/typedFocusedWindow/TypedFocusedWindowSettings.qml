import QtQuick
import qs.Common
import qs.Modules.Plugins
import qs.DCommon.Widgets

PluginSettings {
    id: root
    pluginId: "typedFocusedWindow"

    StyledText {
        width: parent.width
        text: "Focused Window (Typed)"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Theme.fontWeightMedium
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "Rules match the window class (run: hyprctl activewindow | grep class). Checked top to bottom, first match wins. Match type: exact, contains or regex (case-insensitive) on the window class, or process = regex on the program running inside a terminal (nvim, claude, btop…). Process rules always win over class rules."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    ListSettingWithInput {
        settingKey: "rules"
        label: "Type rules"
        description: "If the list is empty, the built-in defaults are used."
        // keep in sync with defaultRules in TypedFocusedWindow.qml
        defaultValue: [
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
        fields: [
            {id: "type", label: "Match", placeholder: "contains / process", width: 130, default: "contains"},
            {id: "pattern", label: "Pattern (class)", placeholder: "kitty", width: 260, required: true},
            {id: "label", label: "Label", placeholder: "Terminal", width: 140, required: true}
        ]
    }

    ToggleSetting {
        settingKey: "unknownProcAsName"
        label: "Show unknown terminal programs by name"
        description: "When a program runs in a terminal and no process rule matches, show its name (e.g. \"make\") instead of \"Terminal\""
        defaultValue: false
    }

    StringSetting {
        settingKey: "terminalClasses"
        label: "Terminal window classes (regex)"
        description: "Windows whose class matches are checked for a running program"
        placeholder: "^(kitty|foot|Alacritty)$"
        defaultValue: "^(kitty|org\\.kde\\.konsole|konsole|foot|footclient|Alacritty|com\\.mitchellh\\.ghostty|wezterm|org\\.wezfurlong\\.wezterm|xterm)$"
    }

    SelectionSetting {
        settingKey: "fallback"
        label: "When no rule matches"
        options: [
            {label: "Generic name (Web Browser, File Manager…)", value: "generic"},
            {label: "App name (Zen Browser, Dolphin…)", value: "name"},
            {label: "No prefix", value: "none"}
        ]
        defaultValue: "generic"
    }

    StringSetting {
        settingKey: "separator"
        label: "Separator"
        description: "Shown after the type label (trailing spaces are ignored)"
        placeholder: ":"
        defaultValue: ": "
    }

    StringSetting {
        settingKey: "maxTitleWidth"
        label: "Max title width (px)"
        placeholder: "360"
        defaultValue: "360"
    }

    ToggleSetting {
        settingKey: "showIcon"
        label: "Show app icon"
        defaultValue: false
    }

    ToggleSetting {
        settingKey: "showTitle"
        label: "Show window title"
        description: "Off = show only the type label"
        defaultValue: true
    }
}
