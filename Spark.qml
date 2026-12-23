// StrawHat vertical shell (stage 3)
import QtQuick

// Tiny bar history. `values` is an array, `maxValue` is the full-height value.
Item {
    id: root

    property var values: []
    property real maxValue: 100
    property int slots: 30
    property color barColor: Theme.gold

    implicitWidth: 300
    implicitHeight: 34

    Row {
        anchors.fill: parent
        spacing: 2

        Repeater {
            model: root.slots

            Item {
                id: slot
                required property int index
                readonly property int at: index - (root.slots - root.values.length)
                readonly property real v: at >= 0 ? root.values[at] : -1

                width: (root.width - (root.slots - 1) * 2) / root.slots
                height: root.height

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: slot.v < 0 ? 2 : Math.max(2, root.height * Math.min(1, slot.v / root.maxValue))
                    radius: Math.min(2, width / 2)
                    color: slot.v < 0 ? Theme.surfaceHighest : root.barColor
                    opacity: slot.v < 0 ? 0.6 : 0.35 + 0.65 * (slot.at / Math.max(1, root.values.length - 1))
                }
            }
        }
    }
}
