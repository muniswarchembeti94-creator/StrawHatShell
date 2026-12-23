// StrawHat vertical shell (stage 3)
import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import qs.services as Services

// The status controls of the horizontal bar (Status.qml), laid out for the rail.
//   click          opens the panel for that control, attached to the rail
//   right-click    Wi-Fi / Bluetooth: switch on or off     Clipboard / Brightness: the old menu
//   middle-click   Wi-Fi / Bluetooth: the old menu         Volume: mute
//   scroll         Volume and Brightness: +/- 5%
// The old PopupWindow menus stay available (they open to the right of the rail).
Item {
    id: root

    property real wallX: 64          // x of the rail wall (window coordinates)
    property real popupGap: 8        // space between the wall and an old menu
    property string current: ""      // open panel, to highlight its button
    readonly property bool clipboardOpen: clipboardMenu.visible

    signal request(string name, real cy)
    signal hold()
    signal release()

    implicitWidth: 40
    implicitHeight: col.implicitHeight + 10

    // keeps the clipboard feeder running from the moment the rail starts
    readonly property bool clipReady: ClipState.available

    // ---- Network ----
    readonly property var devices: Networking.devices?.values ?? []
    readonly property var activeDevice: devices.find(d => d.connected) ?? null
    readonly property bool isWifi: activeDevice !== null && activeDevice.type === DeviceType.Wifi
    readonly property bool isWired: activeDevice !== null && activeDevice.type === DeviceType.Wired
    readonly property var activeNetwork: isWifi
        ? ((activeDevice.networks?.values ?? []).find(n => n.connected) ?? null)
        : null
    readonly property int wifiLevel: activeNetwork
        ? Math.max(1, Math.round(activeNetwork.signalStrength * 3))
        : 1

    // ---- Audio ----
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    function bumpVolume(delta) {
        const a = root.sink ? root.sink.audio : null;
        if (!a) return;
        a.volume = Math.max(0, Math.min(1, a.volume + delta));
    }
    function toggleMute() {
        const a = root.sink ? root.sink.audio : null;
        if (a) a.muted = !a.muted;
    }

    // ---- Bluetooth ----
    readonly property var btAdapter: Bluetooth.defaultAdapter

    // brightness shown on the rail: brightnessctl when present, else the old menu's value
    readonly property int brightnessPct: BrightnessState.available
        ? Math.round(BrightnessState.percent * 100) : displayMenu.brightness

    // centre of a button in window coordinates
    function cyOf(item) { return item.mapToItem(null, item.width / 2, item.height / 2).y; }

    // Put an old menu's anchor right of the rail wall, at the height of its button.
    function place(proxy, btn) {
        const top = btn.mapToItem(root, 0, 0).y;
        const wallInRoot = root.mapFromItem(null, root.wallX, 0).x;
        proxy.x = wallInRoot + root.popupGap - 1;
        proxy.y = top;
        proxy.height = btn.height;
    }

    // a status button: full rail width, content centred, highlighted while its panel is open
    component Cell: RailButton {
        property string panel: ""
        anchors.horizontalCenter: parent.horizontalCenter
        implicitWidth: 40
        implicitHeight: 24
        active: panel !== "" && root.current === panel
        onEntered: root.hold()
        onExited: root.release()
    }

    Column {
        id: col
        width: 40
        anchors.horizontalCenter: parent.horizontalCenter
        y: 4
        spacing: 1

        // Wi-Fi
        Cell {
            id: wifiBtn
            panel: "network"
            visible: !root.isWired
            onClicked: ev => {
                if (ev.button === Qt.RightButton) {
                    Networking.wifiEnabled = !Networking.wifiEnabled;
                } else if (ev.button === Qt.MiddleButton) {
                    if (wifiMenu.visible) wifiMenu.visible = false;
                    else if (Date.now() - wifiMenu.lastHidden > 250) { root.place(wifiProxy, wifiBtn); wifiMenu.visible = true; }
                } else {
                    root.request("network", root.cyOf(wifiBtn));
                }
            }

            WifiIcon {
                anchors.centerIn: parent
                color: Theme.text
                offline: root.activeDevice === null
                level: root.wifiLevel
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.isWired
            height: visible ? implicitHeight + 4 : 0
            verticalAlignment: Text.AlignVCenter
            text: "LAN"
            color: Theme.text
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }

        // Bluetooth
        Cell {
            id: btBtn
            panel: "bluetooth"
            onClicked: ev => {
                if (ev.button === Qt.RightButton) {
                    if (root.btAdapter) root.btAdapter.enabled = !root.btAdapter.enabled;
                } else if (ev.button === Qt.MiddleButton) {
                    if (btMenu.visible) btMenu.visible = false;
                    else if (Date.now() - btMenu.lastHidden > 250) { root.place(btProxy, btBtn); btMenu.visible = true; }
                } else {
                    root.request("bluetooth", root.cyOf(btBtn));
                }
            }

            BluetoothIcon { anchors.centerIn: parent }
        }

        Cell {
            id: mediaBtn
            panel: "music"
            onClicked: ev => {
                if (ev.button === Qt.RightButton) MusicState.toggle();
                else root.request("music", root.cyOf(mediaBtn));
            }
            Glyph {
                anchors.centerIn: parent
                name: MusicState.playing ? "pause" : "play"
                color: Theme.text
            }
        }

        // Volume
        Cell {
            id: volBtn
            panel: "audio"
            onClicked: ev => {
                if (ev.button === Qt.MiddleButton) root.toggleMute();
                else root.request("audio", root.cyOf(volBtn));
            }
            onWheeled: ev => root.bumpVolume(ev.angleDelta.y > 0 ? 0.05 : -0.05)

            VolumeIcon {
                anchors.centerIn: parent
                volume: root.sink?.audio?.volume ?? 0
                muted: root.sink?.audio?.muted ?? false
            }
        }

        // Brightness
        Cell {
            id: displayBtn
            panel: "display"
            onClicked: ev => {
                if (ev.button === Qt.RightButton) {
                    root.place(displayProxy, displayBtn);
                    displayMenu.menuOpen = !displayMenu.menuOpen;
                } else {
                    root.request("display", root.cyOf(displayBtn));
                }
            }
            onWheeled: ev => { if (BrightnessState.available) BrightnessState.step(ev.angleDelta.y > 0 ? 0.05 : -0.05); }

            Glyph {
                anchors.centerIn: parent
                name: "sun"
                color: Theme.text
            }
        }

        // Battery
        Cell {
            id: batBtn
            panel: "battery"
            visible: Services.Battery.present
            implicitHeight: 42
            onClicked: root.request("battery", root.cyOf(batBtn))

            Column {
                anchors.centerIn: parent
                spacing: 0

                BatteryIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 16
                    height: 26
                    level: Services.Battery.percent
                    charging: Services.Battery.charging
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Math.round(Services.Battery.percent * 100) + "%"
                    color: Theme.gold
                    font.pixelSize: 9
                    font.weight: Font.Medium
                }
            }
        }

        // Quick Settings — separate from Battery
        Cell {
            id: quickBtn
            panel: "quick"
            onClicked: root.request("quick", root.cyOf(quickBtn))

            Glyph {
                anchors.centerIn: parent
                name: "sliders"
            }
        }

        // Clipboard (its own panel)
        Cell {
            id: clipBtn
            panel: "clipboard"
            visible: Config.showPendingIcons
            onClicked: ev => {
                if (ev.button === Qt.RightButton) {
                    root.place(clipProxy, clipBtn);
                    clipboardMenu.visible = !clipboardMenu.visible;
                } else {
                    root.request("clipboard", root.cyOf(clipBtn));
                }
            }

            Glyph {
                anchors.centerIn: parent
                name: "clipboard"
            }
        }
    }

    // ---- where the old menus attach (moved by place() before one opens) ----
    Item { id: wifiProxy;    width: 1 }
    Item { id: btProxy;      width: 1 }
    Item { id: displayProxy; width: 1 }
    Item { id: clipProxy;    width: 1 }

    WifiMenu      { id: wifiMenu;      anchorItem: wifiProxy }
    BluetoothMenu { id: btMenu;        anchorItem: btProxy }
    DisplayMenu   { id: displayMenu;   anchorItem: displayProxy }
    ClipboardMenu { id: clipboardMenu; anchorItem: clipProxy }
}
