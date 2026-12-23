// StrawHat vertical shell
import QtQuick
import QtQuick.Layouts
import qs.services as Services
import qs.widgets as Widgets

// Premium quick-settings panel: a compact two-column grid of control tiles
// beside the vertical rail. Opens from the rail's fedora button; tiles open the
// full panels (network, bluetooth, audio, display, battery) or toggle in place.
Item {
    id: root

    implicitWidth: grid.implicitWidth + pad * 2
    implicitHeight: grid.implicitHeight + pad * 2

    signal closeRequested()
    signal openPanel(string name)

    readonly property bool sticky: false
    readonly property real pad: 16

    // Unified panel background: elegant dark surface inside the popout shape.
    Rectangle {
        anchors.fill: parent
        radius: 16
        color: Theme.surface
    }

    component ControlTile: Rectangle {
        id: tile

        property string icon: "wifi"
        property int iconLevel: 3
        property string title: ""
        property string subtitle: ""
        property bool active: false
        property bool available: true
        signal clicked()

        implicitWidth: 250
        implicitHeight: 54
        radius: 12

        color: tile.available
            ? (mouse.containsMouse && !tile.active ? Theme.surfaceHigh : Theme.surface)
            : Qt.rgba(Theme.border.r, Theme.border.g, Theme.border.b, 0.14)
        border.width: 1
        border.color: tile.active ? Theme.accent
            : !tile.available ? Qt.rgba(Theme.border.r, Theme.border.g, Theme.border.b, 0.34)
            : (mouse.containsMouse ? Qt.rgba(Theme.border.r, Theme.border.g, Theme.border.b, 0.68)
                : Qt.rgba(Theme.border.r, Theme.border.g, Theme.border.b, 0.40))
        Behavior on color { ColorAnimation { duration: 170 } }
        Behavior on border.color { ColorAnimation { duration: 170 } }

        // tasteful press feedback
        Scale {
            id: press
            origin.x: tile.width / 2
            origin.y: tile.height / 2
            scale: 1
            Behavior on scale { NumberAnimation { duration: 90 } }
        }

        // icon chip
        Rectangle {
            id: chip
            x: 14; anchors.verticalCenter: parent.verticalCenter
            width: 36; height: 36; radius: 10
            color: tile.active ? Theme.accent
                : !tile.available ? Qt.rgba(Theme.border.r, Theme.border.g, Theme.border.b, 0.18)
                : (mouse.containsMouse ? Theme.surfaceHighest : Qt.rgba(Theme.border.r, Theme.border.g, Theme.border.b, 0.12))
            border.width: tile.active ? 0 : 1
            border.color: Qt.rgba(Theme.border.r, Theme.border.g, Theme.border.b, 0.45)
            Behavior on color { ColorAnimation { duration: 160 } }

            Widgets.Glyph {
                anchors.centerIn: parent
                kind: tile.icon
                level: tile.iconLevel
                size: 20
                color: tile.active ? Theme.textOnGold
                    : !tile.available ? Theme.muted : Theme.foreground
            }
        }

        Column {
            x: 62
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 62 - 14
            spacing: 2

            Text {
                width: parent.width
                text: tile.title
                color: tile.available ? Theme.text : Theme.muted
                font.family: "Noto Sans"
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                visible: tile.subtitle !== ""
                width: parent.width
                text: tile.subtitle
                color: tile.available ? Theme.textSecondary : Theme.muted
                font.family: "Noto Sans"
                font.pixelSize: 10
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: tile.available
            cursorShape: Qt.PointingHandCursor
            onPressedChanged: press.scale = pressed ? 0.95 : 1
            onClicked: if (tile.available) tile.clicked()
        }
    }

    Column {
        x: pad
        y: pad
        spacing: 0

        GridLayout {
            id: grid
            columns: 2
            columnSpacing: 10
            rowSpacing: 10

            PHeader {
                Layout.columnSpan: 2
                title: "Quick Menu"
                subtitle: "System controls"
            }

            // Wi-Fi
            ControlTile {
                Layout.preferredWidth: 250
                icon: "wifi"
                iconLevel: Services.Network.level
                title: "Wi-Fi"
                subtitle: !Services.Network.wifiOn ? "Off"
                        : (Services.Network.connected ? Services.Network.ssid : "Disconnected")
                active: Services.Network.wifiOn
                onClicked: root.openPanel("network")
            }

            // Bluetooth
            ControlTile {
                Layout.preferredWidth: 250
                icon: "bluetooth"
                title: "Bluetooth"
                subtitle: {
                    if (!Services.Bluetooth || !Services.Bluetooth.defaultAdapter) return "No adapter"
                    const adapter = Services.Bluetooth.defaultAdapter
                    if (!adapter.enabled) return "Off"
                    const devices = adapter.devices
                    const connected = devices && devices.values
                        ? devices.values.filter(d => d.connected)
                        : []
                    return connected.length > 0 ? connected.length + " connected" : "On"
                }
                active: Services.Bluetooth && Services.Bluetooth.defaultAdapter
                    && Services.Bluetooth.defaultAdapter.enabled
                available: !!Services.Bluetooth && !!Services.Bluetooth.defaultAdapter
                onClicked: root.openPanel("bluetooth")
            }

            // Audio output
            ControlTile {
                Layout.preferredWidth: 250
                icon: "volume"
                iconLevel: Services.Audio.muted ? 0 : (Services.Audio.volume > 0.5 ? 2 : 1)
                title: "Audio"
                subtitle: Services.Audio.muted ? "Muted"
                        : Math.round(Services.Audio.volume * 100) + "%"
                active: !Services.Audio.muted && Services.Audio.volume > 0
                available: Services.Audio.ready
                onClicked: root.openPanel("audio")
            }

            // Brightness
            ControlTile {
                Layout.preferredWidth: 250
                icon: "sun"
                title: "Brightness"
                subtitle: Services.Brightness.available
                        ? Math.round(Services.Brightness.percent * 100) + "%"
                        : "Not available"
                active: Services.Brightness.available && Services.Brightness.percent > 0
                available: Services.Brightness.available
                onClicked: root.openPanel("display")
            }

            // Microphone
            ControlTile {
                Layout.preferredWidth: 250
                icon: "mic"
                iconLevel: Services.Audio.micMuted ? 0 : 2
                title: "Microphone"
                subtitle: Services.Audio.micMuted ? "Muted"
                        : Math.round(Services.Audio.micVolume * 100) + "%"
                active: !Services.Audio.micMuted && Services.Audio.micVolume > 0
                available: Services.Audio.micReady
                onClicked: if (Services.Audio.source) Services.Audio.source.audio.muted = !Services.Audio.source.audio.muted
            }

            // Night Mode
            ControlTile {
                Layout.preferredWidth: 250
                icon: "moon"
                title: "Night Mode"
                subtitle: Services.NightLight.on ? "Enabled" : "Disabled"
                active: Services.NightLight.on
                onClicked: Services.NightLight.toggle()
            }

            // Do Not Disturb
            ControlTile {
                Layout.preferredWidth: 250
                icon: "focus"
                title: "Do Not Disturb"
                subtitle: Services.NotifCenter.dnd ? Services.NotifCenter.dndText : "Off"
                active: Services.NotifCenter.dnd
                onClicked: Services.NotifCenter.toggleDnd()
            }

            // Battery
            ControlTile {
                visible: Services.Battery.present
                Layout.preferredWidth: 250
                icon: "battery"
                iconLevel: Services.Battery.percent > 0.5 ? 2 : 1
                title: "Battery"
                subtitle: Math.round(Services.Battery.percent * 100) + "% · " + Services.Battery.statusText
                active: Services.Battery.charging
                available: Services.Battery.present
                onClicked: root.openPanel("battery")
            }
        }
    }
}
