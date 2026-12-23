// StrawHat vertical shell (stage 3)
import QtQuick
import Quickshell.Bluetooth

// Bluetooth through Quickshell's own API: adapter on/off, scan, connect / disconnect.
// Pairing a brand-new device is still easiest in the old menu (middle-click the button).
Item {
    id: root

    implicitWidth: 280
    implicitHeight: col.implicitHeight

    readonly property var adapter: Bluetooth.defaultAdapter
    property bool startedScan: false

    readonly property var devices: {
        const list = adapter?.devices?.values ?? [];
        return list
            .filter(d => (d.name || d.deviceName))
            .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired)
                            || String(a.name || a.deviceName).localeCompare(String(b.name || b.deviceName)));
    }
    readonly property int connectedCount: devices.filter(d => d.connected).length

    Component.onDestruction: {
        if (root.startedScan && root.adapter) root.adapter.discovering = false;
    }

    Column {
        id: col
        width: parent.width
        spacing: 10

        PHeader {
            width: parent.width
            title: "Bluetooth"
            subtitle: !root.adapter ? "No adapter"
                      : (!root.adapter.enabled ? "Off"
                      : (root.connectedCount > 0 ? root.connectedCount + " connected" : "On"))
            PToggle {
                visible: root.adapter !== null
                checked: root.adapter?.enabled ?? false
                onToggled: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
            }
        }

        Text {
            visible: root.adapter !== null && !root.adapter.enabled
            width: parent.width
            text: "Bluetooth is turned off."
            color: Theme.textSecondary
            font.pixelSize: 13
            bottomPadding: 6
        }

        ListView {
            id: list
            visible: root.adapter?.enabled ?? false
            width: parent.width
            height: Math.min(contentHeight, 250)
            clip: true
            spacing: 2
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            model: root.devices

            delegate: PItem {
                id: row
                required property var modelData
                readonly property bool connecting: modelData.state === BluetoothDeviceState.Connecting
                readonly property bool disconnecting: modelData.state === BluetoothDeviceState.Disconnecting
                width: list.width
                height: 46
                selected: modelData.connected
                onClicked: if (!connecting && !disconnecting) row.modelData.connected = !row.modelData.connected

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 90
                    spacing: 1

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: row.modelData.name || row.modelData.deviceName
                        color: Theme.text
                        font.pixelSize: 13
                        font.weight: row.modelData.connected ? Font.DemiBold : Font.Normal
                    }
                    Text {
                        text: (row.modelData.connected ? "Connected" : (row.modelData.paired ? "Paired" : "Available"))
                              + (row.modelData.batteryAvailable ? "  \u00B7  " + Math.round(row.modelData.battery * 100) + "%" : "")
                        color: row.modelData.connected ? Theme.gold : Theme.textSecondary
                        font.pixelSize: 11
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    text: row.connecting ? "Connecting..." : (row.disconnecting ? "Disconnecting..."
                          : (row.hovered ? (row.modelData.connected ? "Disconnect" : "Connect") : ""))
                    color: Theme.textSecondary
                    font.pixelSize: 11
                }
            }
        }

        Text {
            visible: (root.adapter?.enabled ?? false) && root.devices.length === 0
            width: parent.width
            text: root.adapter?.discovering ? "Looking for devices..." : "No devices yet. Press Scan."
            color: Theme.textSecondary
            font.pixelSize: 13
        }

        Item {
            visible: root.adapter?.enabled ?? false
            width: parent.width
            height: 30

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Scan for devices"
                color: Theme.textSecondary
                font.pixelSize: 12
            }
            PToggle {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                checked: root.adapter?.discovering ?? false
                onToggled: {
                    if (!root.adapter) return;
                    root.adapter.discovering = !root.adapter.discovering;
                    root.startedScan = root.adapter.discovering;
                }
            }
        }
    }
}
