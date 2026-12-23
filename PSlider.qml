// StrawHat vertical shell (stage 3)
import QtQuick

// Horizontal slider for the panels. `value` is 0..1 and is never assigned from here:
// bind it to the real value and react to `moved`.
Item {
    id: root

    property real value: 0
    property bool dimmed: false
    readonly property bool pressed: mouse.pressed
    signal moved(real v)

    implicitWidth: 240
    implicitHeight: 24

    function fromX(x) {
        return Math.max(0, Math.min(1, (x - 8) / Math.max(1, root.width - 16)));
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        x: 8
        width: parent.width - 16
        height: 6
        radius: 3
        color: Theme.surfaceHighest

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.value))
            height: parent.height
            radius: 3
            color: root.dimmed ? Theme.goldDim : Theme.gold
            Behavior on width { enabled: !mouse.pressed; NumberAnimation { duration: 90 } }
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: 8 + (root.width - 16) * Math.max(0, Math.min(1, root.value)) - width / 2
        width: mouse.pressed || mouse.containsMouse ? 16 : 12
        height: width
        radius: width / 2
        color: Theme.text
        Behavior on width { NumberAnimation { duration: 90 } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: m => root.moved(root.fromX(m.x))
        onPositionChanged: m => { if (pressed) root.moved(root.fromX(m.x)); }
        onWheel: w => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
