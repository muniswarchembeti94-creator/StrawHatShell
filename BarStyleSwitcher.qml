import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

Scope {
    id: root
    property bool opened: false
    property int selected: 0
    readonly property var styles: [
        { id: "horizontal", name: "Horizontal", note: "A calm, full width bar" },
        { id: "vertical", name: "Vertical", note: "A compact rail with attached panels" },
        { id: "dashboard", name: "Dashboard", note: "An expanding dashboard pill" }
    ]
    function toggle() {
        opened = !opened;
        if (opened) {
            selected = Math.max(0, styles.findIndex(s => s.id === Config.layoutMode));
            Qt.callLater(() => keys.forceActiveFocus());
        }
    }
    function move(d) { selected = (selected + d + styles.length) % styles.length; }
    function apply() { Config.setLayout(styles[selected].id); opened = false; }

    PanelWindow {
        id: win
        visible: root.opened
        screen: Quickshell.screens.length ? Quickshell.screens[0] : null
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "strawhat:bar-style"
        WlrLayershell.keyboardFocus: root.opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        MouseArea { anchors.fill: parent; onClicked: root.opened = false }
        Item {
            id: keys
            anchors.fill: parent; focus: root.opened
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) root.opened = false;
                else if (event.key === Qt.Key_Left || event.key === Qt.Key_Up) root.move(-1);
                else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down) root.move(1);
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.apply();
                else return;
                event.accepted = true;
            }
        }
        Rectangle {
            id: card
            anchors.centerIn: parent
            width: Math.min(760, win.width - 36); height: 310
            radius: 28; color: Theme.background; border.width: 1; border.color: Theme.outline
            MouseArea { anchors.fill: parent; onClicked: event => event.accepted = true }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 24; spacing: 16
                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout { spacing: 4
                        Text { text: "BAR STYLE SWITCHER"; color: Theme.gold; font.pixelSize: 11; font.bold: true; font.letterSpacing: 1.2 }
                        Text { text: "Choose your StrawHat layout"; color: Theme.text; font.pixelSize: 19; font.bold: true }
                    }
                    Item { Layout.fillWidth: true }
                    Text { text: "ACTIVE  ·  " + styles.find(s => s.id === Config.layoutMode).name.toUpperCase(); color: Theme.textSecondary; font.pixelSize: 10 }
                }
                RowLayout {
                    Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
                    Repeater {
                        model: root.styles
                        delegate: Rectangle {
                            required property var modelData
                            required property int index
                            Layout.fillWidth: true; Layout.fillHeight: true
                            radius: 20
                            color: index === root.selected ? Theme.surfaceHigh : Theme.surface
                            border.width: index === root.selected ? 2 : 1
                            border.color: modelData.id === Config.layoutMode ? Theme.gold : Theme.outline
                            ColumnLayout {
                                anchors.fill: parent; anchors.margins: 14; spacing: 10
                                Item {
                                    id: previewArea
                                    Layout.fillWidth: true; Layout.fillHeight: true
                                    Rectangle { anchors.fill: parent; radius: 12; color: Theme.background }

                                    Rectangle {
                                        visible: modelData.id === "horizontal"
                                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                                        height: 14; radius: 7; color: Theme.surfaceHigh
                                        Rectangle { x: 7; y: 4; width: 24; height: 6; radius: 3; color: Theme.gold }
                                        Rectangle { anchors.centerIn: parent; width: 16; height: 6; radius: 3; color: Theme.textSecondary }
                                        Rectangle { anchors.right: parent.right; anchors.rightMargin: 7; anchors.verticalCenter: parent.verticalCenter; width: 25; height: 6; radius: 3; color: Theme.textSecondary }
                                    }

                                    Rectangle {
                                        id: rail
                                        visible: modelData.id === "vertical"
                                        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 10 }
                                        width: 16; radius: 8; color: Theme.surfaceHigh
                                        Column {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            anchors.top: parent.top; anchors.topMargin: 10
                                            spacing: 7
                                            Repeater { model: 3; Rectangle { required property int index; width: 6; height: 6; radius: 3; color: index === 1 ? Theme.gold : Theme.textSecondary } }
                                        }
                                    }
                                    Rectangle {
                                        visible: modelData.id === "vertical"
                                        anchors { left: rail.right; leftMargin: 8; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                        height: 34; radius: 12; color: Theme.surfaceHigh; opacity: 0.85
                                    }

                                    Rectangle {
                                        visible: modelData.id === "dashboard"
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.top: parent.top; anchors.topMargin: 10
                                        width: parent.width * 0.44; height: 16; radius: 8; color: Theme.surfaceHigh
                                        Rectangle { anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: Theme.gold }
                                    }
                                    Rectangle {
                                        visible: modelData.id === "dashboard"
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.top: parent.top; anchors.topMargin: 32
                                        width: parent.width * 0.74; height: parent.height - 42; radius: 14
                                        color: "transparent"; border.width: 1; border.color: Theme.textSecondary; opacity: 0.45
                                    }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { text: modelData.name; color: Theme.text; font.pixelSize: 14; font.bold: true }
                                    Item { Layout.fillWidth: true }
                                    Text { visible: modelData.id === Config.layoutMode; text: "✓ ACTIVE"; color: Theme.gold; font.pixelSize: 9; font.bold: true }
                                }
                                Text { Layout.fillWidth: true; text: modelData.note; color: Theme.textSecondary; font.pixelSize: 10; wrapMode: Text.WordWrap }
                            }
                            MouseArea { anchors.fill: parent; onEntered: root.selected = index; onClicked: { root.selected = index; root.apply(); } }
                        }
                    }
                }
                Text { Layout.alignment: Qt.AlignHCenter; text: "←  →  Select     Enter  Apply     Esc  Close"; color: Theme.textSecondary; font.pixelSize: 10 }
            }
        }
    }
}
