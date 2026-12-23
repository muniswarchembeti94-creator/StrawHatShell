// StrawHat vertical shell
import QtQuick
import qs.services as Services
import qs.widgets as Widgets

// Screen/Display panel using Displays service
Item {
    id: root

    readonly property bool sticky: true

    implicitWidth: 280
    implicitHeight: col.implicitHeight

    signal closeRequested()

    Column {
        id: col
        width: parent.width
        spacing: 16

        PHeader {
            width: parent.width
            title: "Displays"
            subtitle: Services.Displays.outputs.length + " display(s)"
        }

        // Internal displays
        Column {
            width: parent.width
            spacing: 8
            Repeater {
                model: Services.Displays.outputs.filter(o => Services.Displays.isInternal(o.name))
                delegate: DisplayItem { display: modelData }
            }
        }

        // External displays
        Column {
            width: parent.width
            spacing: 8
            Repeater {
                model: Services.Displays.outputs.filter(o => !Services.Displays.isInternal(o.name))
                delegate: DisplayItem { display: modelData }
            }
        }

        // Mirror toggle (uses hasMirror property)
        Item {
            width: parent.width
            height: 40
            visible: Services.Displays.hasMirror
            Rectangle {
                anchors.fill: parent; radius: 12
                color: Services.Displays.mirrorFrom !== "" ? Theme.gold : (mouse.containsMouse ? Theme.surfaceHigh : Theme.surface)
                Row { anchors.fill: parent; anchors.margins: 12; spacing: 10
                    Glyph { kind: "screen"; size: 16; color: Services.Displays.mirrorFrom !== "" ? Theme.textOnGold : Theme.text }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: "Mirror"; color: Services.Displays.mirrorFrom !== "" ? Theme.textOnGold : Theme.text; font.pixelSize: 13; font.bold: true }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: Services.Displays.mirrorFrom + " → " + Services.Displays.mirrorTo; color: Theme.textSecondary; font.pixelSize: 11 }
                }
                MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { Services.Displays.mirrorFrom = ""; Services.Displays.mirrorTo = ""; } }
            }
        }

        // Identify button
        Rectangle {
            width: parent.width; height: 40; radius: 12
            color: Services.Displays.identifying ? Theme.gold : (idMouse.containsMouse ? Theme.surfaceHigh : Theme.surface)
            Row { anchors.fill: parent; anchors.margins: 12; spacing: 10
                Glyph { kind: "focus"; size: 16; color: Services.Displays.identifying ? Theme.textOnGold : Theme.text }
                Text { anchors.verticalCenter: parent.verticalCenter; text: "Identify"; color: Services.Displays.identifying ? Theme.textOnGold : Theme.text; font.pixelSize: 13; font.bold: true }
            }
            MouseArea { id: idMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Services.Displays.identifying = !Services.Displays.identifying }
        }

        // Brightness slider
        Item {
            width: parent.width
            visible: Services.Brightness.available
            Column {
                width: parent.width; spacing: 8
                Row { spacing: 8
                    Text { text: "Brightness"; color: Theme.textSecondary; font.pixelSize: 12 }
                    Text { text: Math.round(Services.Brightness.percent * 100) + "%"; color: Theme.gold; font.pixelSize: 13; font.bold: true }
                }
                Widgets.SliderBar {
                    width: parent.width; height: 26
                    value: Services.Brightness.percent
                    icon: "sun"
                    onMoved: v => Services.Brightness.setPercent(v)
                }
            }
        }
    }
}

// Reusable display item
component DisplayItem: Item {
    property var display: null
    width: parent.width; height: col.implicitHeight

    readonly property bool isOn: display.on
    readonly property string displayName: display.name
    readonly property string displayMode: display.width + "x" + display.height + "@" + display.hz.toFixed(2)

    Column {
        id: col
        width: parent.width; spacing: 6

        Row { spacing: 8
            Rectangle { width: 32; height: 32; radius: 8; color: isOn ? Theme.gold : Theme.surface; border.width: 1; border.color: Theme.outline; opacity: 0.5 }
            Column { spacing: 1
                Text { text: displayName; color: Theme.foreground; font.pixelSize: 13; font.bold: true }
                Text { text: isOn ? displayMode : "Off"; color: isOn ? Theme.textSecondary : Theme.textSecondary; font.pixelSize: 11 }
            }
            Item { Layout.fillWidth: true }
            PToggle { checked: isOn; onToggled: Services.Displays.setEnabled(display.name, !isOn) }
        }

        Row { spacing: 6; visible: isOn
            Rectangle { width: (parent.width - 12) / 3; height: 32; radius: 8; color: mouseLeft.containsMouse ? Theme.surfaceHigh : Theme.surface; Text { anchors.centerIn: parent; text: "Left"; color: Theme.text; font.pixelSize: 11 }; MouseArea { id: mouseLeft; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Services.Displays.place(display.name, "left") } }
            Rectangle { width: (parent.width - 12) / 3; height: 32; radius: 8; color: mouseMirror.containsMouse ? Theme.surfaceHigh : Theme.surface; Text { anchors.centerIn: parent; text: "Mirror"; color: Theme.text; font.pixelSize: 11 }; MouseArea { id: mouseMirror; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Services.Displays.mirrorFrom = display.name; Services.Displays.mirrorTo = Services.Displays.refFor(display.name)?.name || ""; } } }
            Rectangle { width: (parent.width - 12) / 3; height: 32; radius: 8; color: mouseRight.containsMouse ? Theme.surfaceHigh : Theme.surface; Text { anchors.centerIn: parent; text: "Right"; color: Theme.text; font.pixelSize: 11 }; MouseArea { id: mouseRight; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Services.Displays.place(display.name, "right") } }
        }
    }
}