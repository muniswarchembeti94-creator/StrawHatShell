// StrawHat vertical shell (stage 2)
import QtQuick
import Quickshell

// Compact stacked time and date for the vertical rail.
Item {
    id: root

    property bool longDate: false
    signal activated()
    signal entered()
    signal exited()

    implicitWidth: 40
    implicitHeight: col.implicitHeight + 14

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        id: col
        anchors.centerIn: parent
        spacing: 7

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: -2

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, "HH")
                color: Theme.text
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, "mm")
                color: Theme.text
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 0

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, root.longDate ? "MMMM" : "ddd")
                color: Theme.textSecondary
                font.pixelSize: 11
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, root.longDate ? "yyyy" : "d MMM")
                color: Theme.gold
                font.pixelSize: root.longDate ? 11 : 15
                font.weight: Font.DemiBold
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.entered()
        onExited: root.exited()
        onClicked: {
            root.longDate = !root.longDate
            root.activated()
        }
    }
}
