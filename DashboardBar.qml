import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root
    required property var modelData
    screen: modelData
    anchors { top: true }
    margins { top: 8 }
    implicitWidth: 520
    implicitHeight: panel.height + 4
    color: "transparent"
    exclusionMode: ExclusionMode.Auto
    WlrLayershell.namespace: "strawhat:dashboard"

    property bool expanded: false
    Rectangle {
        id: panel
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
        width: root.expanded ? 520 : 370
        height: root.expanded ? 176 : 42
        radius: root.expanded ? 24 : 21
        color: Theme.barBackground
        border.width: 1
        border.color: Theme.barBorder
        clip: true
        Behavior on width { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }

        HoverHandler {
            onHoveredChanged: root.expanded = hovered
        }
        TapHandler { onTapped: root.expanded = !root.expanded }

        RowLayout {
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 12 }
            height: 28
            Workspaces { outputName: root.modelData.name }
            Item { Layout.fillWidth: true }
            Clock {}
            Item { Layout.fillWidth: true }
            Status {}
        }

        RowLayout {
            anchors { top: parent.top; topMargin: 54; left: parent.left; right: parent.right; margins: 18 }
            spacing: 12
            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true; radius: 17
                color: Theme.surface
                Column {
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter; leftMargin: 16 }
                    spacing: 5
                    Text { text: "SYSTEM"; color: Theme.textSecondary; font.pixelSize: 10; font.bold: true }
                    Text { text: "CPU  " + Stats.cpuPercent + "%     MEMORY  " + Stats.ramPercent + "%"; color: Theme.text; font.pixelSize: 13 }
                }
            }
            Rectangle {
                Layout.preferredWidth: 166; Layout.fillHeight: true; radius: 17
                color: Theme.surface
                Column {
                    anchors.centerIn: parent; spacing: 6
                    Text { text: "WORKSPACE"; color: Theme.textSecondary; font.pixelSize: 10; font.bold: true }
                    Text { text: "StrawHat  ·  " + root.modelData.name; color: Theme.gold; font.pixelSize: 13 }
                }
            }
        }
    }
}
