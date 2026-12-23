pragma Singleton
import QtQuick
import Quickshell
import "../../theme-switcher" as StrawHatTheme

Singleton {
    readonly property color island: StrawHatTheme.Theme.bgBase
    readonly property color foreground: StrawHatTheme.Theme.textPrimary
    readonly property color muted: StrawHatTheme.Theme.textMuted
    readonly property color border: StrawHatTheme.Theme.bgBorder
    readonly property color accent: StrawHatTheme.Theme.accentPrimary
    readonly property color danger: StrawHatTheme.Theme.accentRed
    readonly property color surfaceSoft: StrawHatTheme.Theme.bgSurface
    readonly property color islandHover: StrawHatTheme.Theme.bgHover
    readonly property string fontFamily: "Noto Sans"
    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t, 1)
    }
}
