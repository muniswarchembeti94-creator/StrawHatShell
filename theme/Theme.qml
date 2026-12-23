pragma Singleton

import QtQuick
import Quickshell
import qs.services
import "../theme-switcher" as StrawHatTheme
import "themes.js" as ThemeLib

// ZenoShell's visual tokens are computed from StrawHat's live Matugen palette.
// Appearance changes only choose a recipe over those colors; no pywal file or
// wallpaper state is read or written here.
Singleton {
    id: root

    readonly property var palette: ({
        bg: StrawHatTheme.Theme.bgBase.toString(),
        fg: StrawHatTheme.Theme.textPrimary.toString(),
        c: [StrawHatTheme.Theme.bgSurface.toString(),
            StrawHatTheme.Theme.accentRed.toString(),
            StrawHatTheme.Theme.accentGreen.toString(),
            StrawHatTheme.Theme.accentOrange.toString(),
            StrawHatTheme.Theme.accentPrimary.toString(),
            StrawHatTheme.Theme.accentCyan.toString(),
            StrawHatTheme.Theme.textSecondary.toString(),
            StrawHatTheme.Theme.textPrimary.toString(),
            StrawHatTheme.Theme.textMuted.toString(),
            StrawHatTheme.Theme.accentRed.toString(),
            StrawHatTheme.Theme.accentGreen.toString(),
            StrawHatTheme.Theme.accentOrange.toString(),
            StrawHatTheme.Theme.accentPrimary.toString(),
            StrawHatTheme.Theme.accentCyan.toString(),
            StrawHatTheme.Theme.textSecondary.toString(),
            StrawHatTheme.Theme.textPrimary.toString()]
    })
    readonly property bool light: Appearance.mode === "light"
        || (Appearance.mode === "auto" && !StrawHatTheme.Theme.isDark)
    readonly property var scheme: ThemeLib.compute(palette, Appearance.theme, light)

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t,
                       a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t, 1)
    }
    function preview(id) { return ThemeLib.compute(palette, id, light) }

    readonly property color background: scheme.background
    readonly property color foreground: scheme.foreground
    readonly property color accent: scheme.accent
    readonly property color note: scheme.note
    readonly property color muted: scheme.muted
    readonly property color danger: scheme.danger
    readonly property color island: scheme.island
    readonly property color islandHover: scheme.islandHover
    readonly property color surfaceSoft: scheme.surfaceSoft
    readonly property color border: scheme.border
    readonly property color scrim: Qt.rgba(island.r, island.g, island.b, 0.58)

    readonly property int islandHeight: 34
    readonly property int gap: 8
    readonly property int padding: 14
    readonly property int topMargin: 6
    readonly property int weekStart: Settings.weekStart
    readonly property string fontFamily: "Noto Sans"
    readonly property int fontSize: 13
}
