// StrawHat vertical shell (stage 3)
import QtQuick

// Panel title with room for a control on the right (children go there).
Item {
    id: root

    property string title: ""
    property string subtitle: ""
    default property alias trailing: slot.data

    implicitHeight: 34

    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Text {
            text: root.title
            color: Theme.text
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }
        Text {
            visible: text !== ""
            text: root.subtitle
            color: Theme.textSecondary
            font.pixelSize: 11
        }
    }

    Row {
        id: slot
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
    }
}
