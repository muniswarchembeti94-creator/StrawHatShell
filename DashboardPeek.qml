import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

Scope {
    id: root
    property bool opened: false
    function toggle() { opened = !opened }

    PanelWindow {
        id: win
        visible: root.opened
        screen: Quickshell.screens.length ? Quickshell.screens[0] : null
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "strawhat:dashboard-peek"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        Rectangle { anchors.fill: parent; color: "#88000000" }
        MouseArea { anchors.fill: parent; onClicked: root.opened = false }
        Rectangle {
            width: Math.min(560, win.width - 36); height: 190
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.opened ? parent.height - height - 42 : parent.height + 12
            radius: 25; color: Theme.background; border.width: 1; border.color: Theme.outline
            Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
            MouseArea { anchors.fill: parent; onClicked: event => event.accepted = true }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 18; spacing: 12
                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout { spacing: 2
                        Text { text: Qt.formatDateTime(new Date(), "dddd, d MMMM"); color: Theme.textSecondary; font.pixelSize: 11 }
                        Text { text: Qt.formatDateTime(new Date(), "h:mm AP"); color: Theme.text; font.pixelSize: 22; font.bold: true }
                    }
                    Item { Layout.fillWidth: true }
                    Text { text: "DASHBOARD PEEK"; color: Theme.gold; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1 }
                }
                RowLayout {
                    Layout.fillWidth: true; Layout.fillHeight: true; spacing: 10
                    Repeater {
                        model: [
                            { label: "CPU", value: Stats.cpuPercent + "%" },
                            { label: "MEMORY", value: Stats.ramPercent + "%" },
                            { label: "CPU TEMP", value: SysState.hasTemp ? SysState.temp + "°C" : "—" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true; Layout.fillHeight: true; radius: 16; color: Theme.surface
                            Column { anchors.centerIn: parent; spacing: 6
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.label; color: Theme.textSecondary; font.pixelSize: 9; font.bold: true }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.value; color: Theme.gold; font.pixelSize: 17; font.bold: true }
                            }
                        }
                    }
                    Rectangle {
                        Layout.preferredWidth: 100; Layout.fillHeight: true; radius: 16; color: Theme.surfaceHigh
                        Text { anchors.centerIn: parent; text: "Close  ×"; color: Theme.text; font.pixelSize: 12 }
                        MouseArea { anchors.fill: parent; onClicked: root.opened = false }
                    }
                }
            }
        }
    }
}
