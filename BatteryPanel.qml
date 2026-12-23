// StrawHat vertical shell (stage 3)
import QtQuick
import Quickshell.Services.UPower

// Battery level, time left and the power profile.
Item {
    id: root

    readonly property bool sticky: false

    implicitWidth: 280
    implicitHeight: col.implicitHeight

    readonly property var dev: {
        if (UPower.displayDevice && UPower.displayDevice.isLaptopBattery) return UPower.displayDevice;
        const m = UPower.devices;
        const list = m?.values ?? m ?? [];
        return list.find(d => d.isLaptopBattery) ?? null;
    }
    readonly property real pct: dev?.percentage ?? 0
    readonly property bool onBattery: UPower.onBattery
    readonly property bool full: !onBattery && pct >= 0.995

    function fmt(sec) {
        if (!(sec > 0)) return "";
        const h = Math.floor(sec / 3600);
        const m = Math.round((sec % 3600) / 60);
        return h > 0 ? h + " h " + m + " min" : m + " min";
    }

    readonly property string status: full ? "Fully charged" : (onBattery ? "On battery" : "Charging")
    readonly property string timeText: {
        if (full || !dev) return "";
        const s = onBattery ? fmt(dev.timeToEmpty) : fmt(dev.timeToFull);
        return s === "" ? "" : s + (onBattery ? " left" : " to full");
    }

    Column {
        id: col
        width: parent.width
        spacing: 16

        PHeader { width: parent.width; title: "Battery"; subtitle: root.dev ? root.status : "No battery found" }

        Row {
            visible: root.dev !== null
            spacing: 14

            Text {
                text: Math.round(root.pct * 100) + "%"
                color: root.onBattery && root.pct < 0.2 ? Theme.danger : Theme.gold
                font.pixelSize: 38
                font.weight: Font.DemiBold
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Text {
                    visible: text !== ""
                    text: root.timeText
                    color: Theme.text
                    font.pixelSize: 14
                }
                Text {
                    text: root.onBattery ? "Unplugged" : "Plugged in"
                    color: Theme.textSecondary
                    font.pixelSize: 12
                }
            }
        }

        Rectangle {
            visible: root.dev !== null
            width: parent.width
            height: 8
            radius: 4
            color: Theme.surfaceHighest
            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, root.pct))
                height: parent.height
                radius: 4
                color: root.onBattery && root.pct < 0.2 ? Theme.danger : Theme.gold
                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
            }
        }

        Column {
            width: parent.width
            spacing: 8
            visible: root.dev !== null && typeof PowerProfiles !== "undefined"

            Text { text: "Power profile"; color: Theme.textSecondary; font.pixelSize: 12 }

            Row {
                spacing: 6

                component Profile: Item {
                    id: pf
                    property string label: ""
                    property bool on: false
                    signal picked()
                    width: (col.width - 12) / 3
                    height: 34
                    Rectangle {
                        anchors.fill: parent
                        radius: 12
                        color: pf.on ? Theme.gold : (m.containsMouse ? Theme.surfaceHighest : Theme.surface)
                        Behavior on color { ColorAnimation { duration: 100 } }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: pf.label
                        color: pf.on ? Theme.textOnGold : Theme.text
                        font.pixelSize: 12
                        font.weight: pf.on ? Font.DemiBold : Font.Normal
                    }
                    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pf.picked() }
                }

                Profile {
                    label: "Saver"
                    on: typeof PowerProfiles !== "undefined" && PowerProfiles.profile === PowerProfile.PowerSaver
                    onPicked: if (typeof PowerProfiles !== "undefined") PowerProfiles.profile = PowerProfile.PowerSaver
                }
                Profile {
                    label: "Balanced"
                    on: typeof PowerProfiles !== "undefined" && PowerProfiles.profile === PowerProfile.Balanced
                    onPicked: if (typeof PowerProfiles !== "undefined") PowerProfiles.profile = PowerProfile.Balanced
                }
                Profile {
                    label: "Performance"
                    on: typeof PowerProfiles !== "undefined" && PowerProfiles.profile === PowerProfile.Performance
                    onPicked: if (typeof PowerProfiles !== "undefined") PowerProfiles.profile = PowerProfile.Performance
                }
            }
        }
    }
}
