pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    // Weather (Open-Meteo, no API key). Default coordinates: Doha. Change to your city.
    readonly property real weatherLatitude: 25.2854
    readonly property real weatherLongitude: 51.5310
    readonly property bool weatherFahrenheit: false
    readonly property int weatherRefreshMinutes: 30

    readonly property int statsIntervalMs: 3000
    readonly property int cavaBars: 8

    readonly property int titleMaxWidth: 220
    readonly property int mediaTextMaxWidth: 170

    // Tint the Fedora logo gold. false = original icon colours.
    readonly property bool logoTint: true
    readonly property bool autoTheme: true
    // Leave empty so WallpaperService's user-selected wallpaper/state is used.
    readonly property string wallpaperPath: ""
    readonly property string wallpaperStateFile: ""
    readonly property bool popupGrabFocus: true
    // -1..1. Raise if the tinted logo looks too dark, lower if washed out.
    readonly property real logoBrightness: 0.35
    // Clipboard and bell are visual only until those modules exist
    readonly property bool showPendingIcons: true
    property string layoutMode: "vertical"

    FileView {
        id: styleFile
        path: Quickshell.env("HOME") + "/.config/strawhat/bar-style.conf"
        onTextChanged: {
            const value = styleFile.text().trim();
            if (["horizontal", "vertical", "dashboard", "island"].includes(value))
                Config.layoutMode = value;
        }
    }

    Process {
        id: saveStyle
        command: []
        running: false
    }

    function setLayout(value) {
        if (!["horizontal", "vertical", "dashboard", "island"].includes(value)) return;
        layoutMode = value;
        saveStyle.command = ["sh", "-c", 'mkdir -p "$HOME/.config/strawhat"; printf "%s" "$1" > "$HOME/.config/strawhat/bar-style.conf"', "sh", value];
        saveStyle.running = true;
    }
}
