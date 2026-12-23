// StrawHat vertical shell (stage 3)
import QtQuick

// Screen brightness. The percentage on the rail comes from the same source.
Item {
    id: root

    readonly property bool sticky: true

    implicitWidth: 280
    implicitHeight: col.implicitHeight

    Column {
        id: col
        width: parent.width
        spacing: 14

        PHeader {
            width: parent.width
            title: "Brightness"
            subtitle: BrightnessState.available ? BrightnessState.device : "Not available"
            Text {
                visible: BrightnessState.available
                text: Math.round(BrightnessState.percent * 100) + "%"
                color: Theme.gold
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
        }

        PSlider {
            visible: BrightnessState.available
            width: parent.width
            value: BrightnessState.percent
            onMoved: v => BrightnessState.setPercent(v)
        }

        Row {
            visible: BrightnessState.available
            spacing: 6

            Repeater {
                model: [0.25, 0.5, 0.75, 1.0]

                Item {
                    id: preset
                    required property real modelData
                    width: (col.width - 18) / 4
                    height: 32
                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: Math.abs(BrightnessState.percent - preset.modelData) < 0.03 ? Theme.gold
                             : (pm.containsMouse ? Theme.surfaceHigh : Theme.surface)
                        Behavior on color { ColorAnimation { duration: 100 } }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: Math.round(preset.modelData * 100) + "%"
                        color: Math.abs(BrightnessState.percent - preset.modelData) < 0.03 ? Theme.textOnGold : Theme.text
                        font.pixelSize: 12
                    }
                    MouseArea {
                        id: pm
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: BrightnessState.setPercent(preset.modelData)
                    }
                }
            }
        }

        Text {
            visible: !BrightnessState.available
            width: parent.width
            wrapMode: Text.WordWrap
            color: Theme.textSecondary
            font.pixelSize: 12
            text: "brightnessctl did not report a backlight. Install it with:\n  sudo dnf install brightnessctl\nReading mode is still on right-click of the brightness button."
        }
    }
}
