// StrawHat vertical shell (stage 3)
import QtQuick
import Quickshell

// Opened from the logo: the focused window (what the horizontal bar showed on its left)
// and a button for niri's overview.
Item {
    id: root

    implicitWidth: 300
    implicitHeight: col.implicitHeight

    readonly property var entry: Niri.focusedAppId !== ""
        ? DesktopEntries.heuristicLookup(Niri.focusedAppId) : null

    Column {
        id: col
        width: parent.width
        spacing: 14

        PHeader { width: parent.width; title: "Focused window" }

        Row {
            spacing: 12
            width: parent.width

            Rectangle {
                id: iconBox
                width: 46
                height: 46
                radius: 13
                color: Theme.surface

                Image {
                    anchors.centerIn: parent
                    width: 28
                    height: 28
                    sourceSize.width: 56
                    sourceSize.height: 56
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    smooth: true
                    source: root.entry?.icon ? Quickshell.iconPath(root.entry.icon) : ""
                    visible: status === Image.Ready
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - iconBox.width - 12
                spacing: 2

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: Niri.focusedAppId === "" ? "Nothing focused" : (root.entry?.name ?? Niri.focusedAppId)
                    color: Theme.text
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    visible: text !== ""
                    text: Niri.focusedTitle
                    color: Theme.textSecondary
                    font.pixelSize: 12
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 38
            radius: 12
            color: ov.containsMouse ? Qt.rgba(Theme.gold.r, Theme.gold.g, Theme.gold.b, 0.9) : Theme.gold
            Behavior on color { ColorAnimation { duration: 100 } }
            Text { anchors.centerIn: parent; text: "Open overview"; color: Theme.textOnGold; font.pixelSize: 13; font.weight: Font.DemiBold }
            MouseArea {
                id: ov
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Niri.action("toggle-overview")
            }
        }
    }
}
