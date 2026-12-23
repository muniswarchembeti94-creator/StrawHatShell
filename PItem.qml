// StrawHat vertical shell (stage 3)
import QtQuick

// A clickable list row. Children are placed inside it with 10px side padding.
Item {
    id: root

    property bool selected: false
    property bool clickable: true
    readonly property bool hovered: mouse.containsMouse
    default property alias content: slot.data
    signal clicked(var ev)

    implicitWidth: 300
    implicitHeight: 44

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: root.selected ? Qt.rgba(Theme.gold.r, Theme.gold.g, Theme.gold.b, 0.14)
             : (root.clickable && mouse.containsMouse ? Qt.rgba(Theme.gold.r, Theme.gold.g, Theme.gold.b, 0.08) : "transparent")
        Behavior on color { ColorAnimation { duration: 100 } }
    }

    Item {
        id: slot
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        z: -1
        onClicked: m => { if (root.clickable) root.clicked(m); }
    }
}
