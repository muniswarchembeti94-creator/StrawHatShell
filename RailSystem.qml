// StrawHat vertical shell (stage 3)
import QtQuick

// CPU, temperature and RAM, always visible on the rail. Click for the system panel.
Item {
    id: root

    property bool active: false
    signal clicked(var ev)
    signal entered()
    signal exited()

    implicitWidth: 40
    implicitHeight: col.implicitHeight + 12

    readonly property bool hot: SysState.temp >= 80

    // thermometer drawn from two shapes
    component Thermo: Item {
        implicitWidth: 11
        implicitHeight: 14
        property color tint: Theme.text
        Rectangle { x: 4; y: 0; width: 3; height: 9; radius: 1.5; color: parent.tint }
        Rectangle { x: 2; y: 7; width: 7; height: 7; radius: 3.5; color: parent.tint }
    }

    component Line: Row {
        id: line
        property string value: ""
        property color tint: Theme.gold
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 2
        default property alias icon: iconSlot.data
        Item {
            id: iconSlot
            width: 12
            height: 12
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: line.value
            color: line.tint
            font.pixelSize: 10
            font.weight: Font.Medium
        }
    }

    Column {
        id: col
        anchors.centerIn: parent
        spacing: 4

        Line {
            value: Stats.cpuPercent + "%"
            Glyph { anchors.centerIn: parent; width: 13; height: 13; name: "cpu"; color: Theme.text }
        }
        Line {
            value: SysState.hasTemp ? SysState.temp + "\u00B0" : "--"
            tint: root.hot ? Theme.red : Theme.gold
            Thermo { anchors.centerIn: parent; tint: root.hot ? Theme.red : Theme.text }
        }
        Line {
            value: Stats.ramPercent + "%"
            Glyph { anchors.centerIn: parent; width: 13; height: 13; name: "ram"; color: Theme.text }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: m => root.clicked(m)
        onEntered: root.entered()
        onExited: root.exited()
    }
}
