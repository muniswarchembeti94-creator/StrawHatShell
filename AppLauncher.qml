import QtQuick
import Quickshell
import Quickshell.Wayland
import "zenoshell/widgets" as Zeno
import "zenoshell/theme" as ZTheme

Scope {
    id: root
    property bool opened: false
    property bool reallyVisible: false

    function toggle() {
        opened = !opened
        if (opened) Qt.callLater(() => launcher.reset())
    }

    onOpenedChanged: {
        if (opened) reallyVisible = true
        else closeTimer.start()
    }

    Timer {
        id: closeTimer
        interval: 320
        onTriggered: if (!root.opened) root.reallyVisible = false
    }

    PanelWindow {
        id: win
        visible: root.reallyVisible
        screen: Quickshell.screens.length ? Quickshell.screens[0] : null
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "strawhat:launcher"
        WlrLayershell.keyboardFocus: root.opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            enabled: root.opened
            onClicked: root.opened = false
        }

        Rectangle {
            id: card
            width: Math.min(620, (win.screen ? win.screen.width : 1920) - 40)
            height: Math.min(500, (win.screen ? win.screen.height : 1080) - 60)
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.opened ? win.height - height - 28 : win.height
            radius: 26
            color: ZTheme.Theme.island
            border.width: 1
            border.color: ZTheme.Theme.border
            clip: true
            Behavior on y { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

            MouseArea { anchors.fill: parent; onClicked: mouse => mouse.accepted = true }

            Zeno.LauncherView {
                id: launcher
                anchors.fill: parent
                onCloseRequested: root.opened = false
            }
        }
    }
}
