pragma Singleton
import QtQuick
import Quickshell
import "theme-switcher" as ThemeSwitch

Singleton {
    readonly property color background: ThemeSwitch.Theme.bgBase
    readonly property color surface: ThemeSwitch.Theme.bgSurface
    readonly property color surfaceHigh: ThemeSwitch.Theme.bgHover
    readonly property color surfaceHighest: ThemeSwitch.Theme.bgSelected
    readonly property color surfaceElevated: ThemeSwitch.Theme.bgSelected

    readonly property color gold: ThemeSwitch.Theme.accentPrimary
    readonly property color goldDim: ThemeSwitch.Theme.textMuted
    readonly property color textOnGold: ThemeSwitch.Theme.bgBase

    readonly property color red: ThemeSwitch.Theme.accentRed
    readonly property color error: ThemeSwitch.Theme.accentRed
    readonly property color text: ThemeSwitch.Theme.textPrimary
    readonly property color textSecondary: ThemeSwitch.Theme.textSecondary
    readonly property color outline: ThemeSwitch.Theme.bgBorder
    readonly property color green: ThemeSwitch.Theme.accentGreen

    readonly property color island: ThemeSwitch.Theme.bgSurface
    readonly property color islandHover: ThemeSwitch.Theme.bgHover
    readonly property color surfaceSoft: ThemeSwitch.Theme.bgHover
    readonly property color border: ThemeSwitch.Theme.bgBorder
    readonly property color scrim: Qt.rgba(ThemeSwitch.Theme.bgSurface.r, ThemeSwitch.Theme.bgSurface.g, ThemeSwitch.Theme.bgSurface.b, 0.58)
    readonly property color accent: ThemeSwitch.Theme.accentPrimary
    readonly property color note: ThemeSwitch.Theme.accentCyan
    readonly property color muted: ThemeSwitch.Theme.textMuted
    readonly property color danger: ThemeSwitch.Theme.accentRed
    readonly property color foreground: ThemeSwitch.Theme.textPrimary

    readonly property bool barAtTop: true
    readonly property int barHeight: 30
    readonly property int barRadius: 9
    readonly property int barMargin: 6

    readonly property real barOpacity: 0.94
    readonly property color barBackground: Qt.rgba(ThemeSwitch.Theme.bgBase.r, ThemeSwitch.Theme.bgBase.g, ThemeSwitch.Theme.bgBase.b, barOpacity)
    readonly property color barBorder: Qt.rgba(ThemeSwitch.Theme.bgBorder.r, ThemeSwitch.Theme.bgBorder.g, ThemeSwitch.Theme.bgBorder.b, 0.22)

    readonly property int iconSize: 15
    readonly property int pillSize: 20
    readonly property int fontSize: 13
}
