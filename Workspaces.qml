pragma ComponentBehavior: Bound

import QtQuick

Grid {
    id: root

    required property string outputName
    // Dashboard uses the compact horizontal layout; the vertical rail uses the
    // same workspace delegate and Niri actions with its marker turned sideways.
    property bool vertical: false
    flow: vertical ? Grid.TopToBottom : Grid.LeftToRight
    columns: vertical ? 1 : 0
    rows: vertical ? 0 : 1
    spacing: vertical ? 3 : 9

    Repeater {
        id: repeater
        model: Niri.workspacesFor(root.outputName)

        delegate: Item {
            id: workspace

            required property var modelData
            required property int index

            readonly property bool active: modelData.is_active

            width: root.vertical ? 25 : 18
            height: root.vertical ? 18 : 25

            Text {
                x: 0
                y: root.vertical ? 1 : 3
                width: parent.width
                height: root.vertical ? parent.height : 16

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                text: workspace.modelData.idx
                color: workspace.active ? Theme.text : Theme.textSecondary

                font.pixelSize: 12
                font.weight: Font.Normal
            }

            Rectangle {
                x: root.vertical ? 1 : (parent.width - width) / 2
                y: root.vertical ? (parent.height - height) / 2 : 20
                width: root.vertical ? 2 : (workspace.active ? 13 : 0)
                height: root.vertical ? (workspace.active ? 13 : 0) : 2
                radius: 1
                color: Theme.gold

                Behavior on width {
                    NumberAnimation { duration: 140 }
                }
                Behavior on height { NumberAnimation { duration: 140 } }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Niri.focusWorkspace(workspace.modelData.idx)
            }

        }
    }
}
