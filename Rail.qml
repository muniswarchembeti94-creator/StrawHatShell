// Slim StrawHat vertical rail, using Niri's live workspace model and the
// existing StrawHat popout actions. Panels are hosted beside this rail.
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.services as Services
import "widgets" as StrawHatWidgets
import qs.widgets as Widgets

Item {
    id: root

    required property string outputName
    property string current: ""
    readonly property bool clipboardOpen: false
    signal request(string name, real cy)
    signal hold()
    signal release()
    signal peek(string name, real cy)
    signal unpeek()
    readonly property bool hovered: railHover.hovered

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var workspaceList: Niri.workspacesFor(outputName).slice(0, 6)
    function cyOf(item) { return item.mapToItem(null, item.width / 2, item.height / 2).y }

    HoverHandler { id: railHover }

    Column {
        id: top
        anchors.horizontalCenter: parent.horizontalCenter
        y: 9
        spacing: 6

        RailButton {
            id: fedora
            anchors.horizontalCenter: parent.horizontalCenter
            width: 44; height: 44
            active: root.current === "quickmenu"
            onClicked: ev => {
                // Left click: Quick Menu (compact system controls)
                // Right click: System Components panel
                root.request(ev.button === Qt.RightButton ? "system" : "quickmenu", root.cyOf(fedora))
            }
            onEntered: { root.hold(); root.peek("quickmenu", root.cyOf(fedora)) }
            onExited: { root.release(); root.unpeek() }

            Logo { anchors.centerIn: parent; clickable: false; width: 22; height: 22 }
        }

        // Six live Niri workspaces, rendered as compact Roman numeral circles.
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 3

            Repeater {
                model: root.workspaceList
                delegate: Item {
                    id: workspace
                    required property var modelData
                    required property int index
                    readonly property bool active: modelData.is_active
                    width: 34; height: 31

                    Rectangle {
                        anchors.centerIn: parent
                        width: 28; height: 28; radius: 14
                        color: workspace.active ? Theme.gold : Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.50)
                        border.width: workspace.active ? 0 : 1
                        border.color: Qt.rgba(Theme.gold.r, Theme.gold.g, Theme.gold.b, 0.18)
                        scale: workspace.active ? 1 : 0.94
                        Behavior on color { ColorAnimation { duration: 180 } }
                        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: ["I", "II", "III", "IV", "V", "VI"][workspace.index]
                        color: workspace.active ? Theme.textOnGold : Theme.text
                        font.family: "Noto Sans"
                        font.pixelSize: 10
                        font.weight: workspace.active ? Font.Bold : Font.Medium
                        Behavior on color { ColorAnimation { duration: 180 } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Niri.focusWorkspace(workspace.modelData.idx)
                    }
            }
        }
    }
    }

    // The media control is always present, even without a current player. Its
    // full MPRIS panel is rendered in Popouts beside the rail, never in it.
    Column {
        id: middle
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        spacing: 7

        RailButton {
            id: media
            anchors.horizontalCenter: parent.horizontalCenter
            width: 44; height: 44
            active: root.current === "music"
            onClicked: {
                if (Services.Media.canToggle) Services.Media.toggle();
                else root.request("music", root.cyOf(media));
            }
            onEntered: { root.hold(); root.peek("music", root.cyOf(media)) }
            onExited: { root.release(); root.unpeek() }
            Widgets.Glyph {
                anchors.centerIn: parent
                kind: Services.Media.playing ? "pause" : "play"
                size: 16
                color: root.current === "music" ? Theme.background : (Services.Media.active ? Theme.gold : Theme.textSecondary)
            }
            Rectangle {
                anchors.right: parent.right; anchors.bottom: parent.bottom
                anchors.rightMargin: 7; anchors.bottomMargin: 7
                width: 5; height: 5; radius: 3
                color: Theme.gold
                visible: Services.Media.active
            }
        }

        RailClock {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            width: 40
            onActivated: root.request("calendar", root.cyOf(clock))
            onEntered: { root.hold(); root.peek("calendar", root.cyOf(clock)) }
            onExited: { root.release(); root.unpeek() }
        }
    }

    // Existing live system services, with the existing popout destinations.
    Column {
        id: bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        spacing: 1

        // Launcher: shared search launcher, pops out attached to the rail button
        // like the timer panel, never obstructing the rail.
        RailButton {
            id: launcher
            width: 44; height: 44
            active: Services.UiState.launcherOpen && Services.UiState.launcherScreen === root.outputName
            onClicked: root.request("launcher", root.cyOf(launcher))
            Widgets.Glyph { anchors.centerIn: parent; kind: "grid"; size: 16; color: launcher.active ? Theme.gold : Theme.text }
        }

        // Screen button (display/mirror controls)
        RailButton {
            id: screen
            width: 44; height: 44
            active: root.current === "screen"
            onClicked: root.request("screen", root.cyOf(screen))
            onEntered: { root.hold(); root.peek("screen", root.cyOf(screen)) }
            onExited: { root.release(); root.unpeek() }
            Widgets.Glyph { anchors.centerIn: parent; kind: "screen"; size: 16; color: Theme.text }
        }

        // Timer button
        RailButton {
            id: timer
            width: 44; height: 44
            active: root.current === "timer"
            onClicked: root.request("timer", root.cyOf(timer))
            onEntered: { root.hold(); root.peek("timer", root.cyOf(timer)) }
            onExited: { root.release(); root.unpeek() }
            Widgets.Glyph { anchors.centerIn: parent; kind: "hourglass"; size: 16; color: Theme.text }
        }

        // Clipboard button
        RailButton {
            id: clipboard
            width: 44; height: 44
            active: root.current === "clipboard"
            onClicked: root.request("clipboard", root.cyOf(clipboard))
            onEntered: { root.hold(); root.peek("clipboard", root.cyOf(clipboard)) }
            onExited: { root.release(); root.unpeek() }
            Widgets.Glyph { anchors.centerIn: parent; kind: "clip"; size: 16; color: Theme.text }
        }

        RailButton {
            id: wifi
            width: 44; height: 44
            active: root.current === "network"
            onClicked: root.request("wifi", root.cyOf(wifi))
            onEntered: { root.hold(); root.peek("wifi", root.cyOf(wifi)) }
            onExited: { root.release(); root.unpeek() }
            Widgets.Glyph { anchors.centerIn: parent; kind: "wifi"; size: 16; level: Services.Network.level; color: Services.Network.wifiOn && Services.Network.connected ? Theme.gold : Theme.text }
        }

        RailButton {
            id: bluetooth
            width: 44; height: 44
            active: root.current === "bluetooth"
            onClicked: root.request("bluetooth", root.cyOf(bluetooth))
            onEntered: { root.hold(); root.peek("bluetooth", root.cyOf(bluetooth)) }
            onExited: { root.release(); root.unpeek() }
            Widgets.Glyph { anchors.centerIn: parent; kind: "bluetooth"; size: 16; color: root.adapter && root.adapter.enabled ? (root.adapter.devices && root.adapter.devices.values && root.adapter.devices.values.some(d => d.connected) ? Theme.gold : Theme.text) : Theme.textSecondary }
        }

        RailButton {
            id: audio
            width: 44; height: 44
            active: root.current === "sound"
            onClicked: root.request("audio", root.cyOf(audio))
            onEntered: { root.hold(); root.peek("audio", root.cyOf(audio)) }
            onExited: { root.release(); root.unpeek() }
            Widgets.Glyph { anchors.centerIn: parent; kind: "volume"; size: 16; level: Services.Audio.muted ? 0 : (Services.Audio.volume > 0.5 ? 3 : 2); color: Services.Audio.muted ? Theme.textSecondary : (Services.Audio.volume > 0 ? Theme.gold : Theme.text) }
        }

        RailButton {
            id: brightness
            width: 44; height: 44
            active: root.current === "display"
            onClicked: root.request("display", root.cyOf(brightness))
            onEntered: { root.hold(); root.peek("display", root.cyOf(brightness)) }
            onExited: { root.release(); root.unpeek() }
            Widgets.Glyph { anchors.centerIn: parent; kind: "sun"; size: 16; color: Services.Brightness.available ? Theme.gold : Theme.textSecondary }
        }

        RailButton {
            id: battery
            width: 44; height: 44
            visible: Services.Battery.present
            active: root.current === "battery"
            onClicked: root.request("battery", root.cyOf(battery))
            onEntered: { root.hold(); root.peek("battery", root.cyOf(battery)) }
            onExited: { root.release(); root.unpeek() }
            StrawHatWidgets.BatteryIcon {
                anchors.centerIn: parent
                width: 18; height: 12
                percent: Services.Battery.percent
                charging: Services.Battery.charging
                outline: Services.Battery.tone
                fillColor: Services.Battery.tone
            }
        }
    }
}
