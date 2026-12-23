import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services as Zeno
import qs.theme as ZTheme
import qs.widgets as ZWidgets

// Single search-launcher host for StrawHat's horizontal bar. The vertical rail
// opens the same widgets/LauncherView through zenoPopouts, attached to its
// launcher button like the timer panel. This host is horizontal-only so the two
// layouts never open a second launcher window.
Variants {
    model: Config.layoutMode === "horizontal" ? Quickshell.screens : []

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        visible: Zeno.UiState.launcherOpen &&
                 (Zeno.UiState.launcherScreen === modelData.name ||
                  (Zeno.UiState.launcherScreen === "" && modelData === Quickshell.screens[0]))

        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "strawhat:zeno-launcher"
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            onClicked: { Zeno.UiState.launcherOpen = false; Zeno.UiState.launcherCentered = false }
        }

        // Horizontal: card pops below the bar centre, attached to the bar like a menu.
        readonly property real barDrop: 72

        Rectangle {
            id: card
            width: Math.min(560, win.width - 48)
            height: Math.min(520, win.height - 48)
            x: (win.width - width) / 2
            y: barDrop
            radius: 24
            color: ZTheme.Theme.island
            border.width: 1
            border.color: ZTheme.Theme.border
            clip: true
            opacity: win.visible ? 1 : 0
            scale: win.visible ? 1 : 0.96
            Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

            MouseArea { anchors.fill: parent; onClicked: event => event.accepted = true }

            ZWidgets.LauncherView {
                anchors.fill: parent
                onCloseRequested: { Zeno.UiState.launcherOpen = false; Zeno.UiState.launcherCentered = false }
            }
        }
    }
}
