import QtQuick
import Quickshell
import Quickshell.Wayland
import "zenoshell/services" as ZServices
import "zenoshell/widgets" as Zeno
import "zenoshell/theme" as ZTheme

Scope {
    id: root
    property bool reallyVisible: false

    Connections {
        target: ZServices.Power
        function onOpenedChanged() {
            if (ZServices.Power.opened) {
                root.reallyVisible = true
                Qt.callLater(() => powerView.reset())
            } else {
                closeTimer.start()
            }
        }
    }

    Timer {
        id: closeTimer
        interval: 280
        onTriggered: if (!ZServices.Power.opened) root.reallyVisible = false
    }

    PanelWindow {
        id: win
        visible: root.reallyVisible
        screen: Quickshell.screens.length ? Quickshell.screens[0] : null
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "strawhat:power"
        WlrLayershell.keyboardFocus: ZServices.Power.opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            enabled: ZServices.Power.opened
            onClicked: ZServices.Power.close()
        }

        Rectangle {
            id: card
            width: 500
            height: 245
            anchors.centerIn: parent
            radius: 26
            color: ZTheme.Theme.island
            border.width: 1
            border.color: ZTheme.Theme.border

            MouseArea { anchors.fill: parent; onClicked: mouse => mouse.accepted = true }

            Zeno.PowerView {
                id: powerView
                anchors.fill: parent
            }
        }
    }
}
