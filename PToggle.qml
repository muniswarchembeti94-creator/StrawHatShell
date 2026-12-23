// StrawHat vertical shell (stage 3)
import QtQuick

// On / off switch.
Item {
    id: root

    property bool checked: false
    signal toggled()

    implicitWidth: 40
    implicitHeight: 22

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.gold : Theme.surfaceHighest
        Behavior on color { ColorAnimation { duration: 120 } }

        Rectangle {
            y: 3
            x: root.checked ? parent.width - width - 3 : 3
            width: parent.height - 6
            height: width
            radius: width / 2
            color: root.checked ? Theme.textOnGold : Theme.textSecondary
            Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
