// StrawHat vertical shell (stage 3)
import QtQuick

// Popout manager. One panel is open at a time. It is wiped out of the rail at the height of the
// button that opened it, kept inside the straight part of the screen frame, and resized
// smoothly when another button takes over.
//
// Panels are loaded on demand (one Loader) and unloaded after they close, so a closed panel
// costs nothing and a broken panel can only break itself. A panel is any Item that sets
// implicitWidth / implicitHeight, and may also have:
//   property bool sticky        stay open when the pointer leaves (clipboard, password entry)
//   property bool wantsKeyboard the window asks the compositor for keyboard focus
//   signal closeRequested()     the panel asks to be closed
//
// Fills the whole rail window; only `maskItem` (the panel body) takes input.
Item {
    id: root

    // geometry of the frame, set by the owner
    property real wallX: 64
    property real inset: 31
    property bool attached: true

    property real fillet: 18
    property real corner: 20
    property real pad: 16

    property string current: ""         // requested panel, "" = closed
    property string shown: ""           // panel in the Loader; kept while closing, cleared after
    property real anchorY: 0            // y of the button that opened it

    readonly property bool expanded: current !== ""
    readonly property Item panel: loader.item
    readonly property bool sticky: expanded && (loader.item?.sticky ?? false)
    readonly property bool wantsKeyboard: expanded && (loader.item?.wantsKeyboard ?? false)
    property alias maskItem: bodyArea

    readonly property var files: ({
        music: "MusicPanel.qml",
        overview: "OverviewPanel.qml",
        system: "SystemPanel.qml",
        network: "NetworkPanel.qml",
        bluetooth: "BluetoothPanel.qml",
        audio: "AudioPanel.qml",
        display: "BrightnessPanel.qml",
        battery: "BatteryPanel.qml",
        clipboard: "ClipboardPanel.qml",
        quick: "QuickPanel.qml",
        launcher: "LauncherView.qml",
        timer: "TimerPanel.qml",
        screen: "ScreenPanel.qml",
        quickmenu: "QuickMenu.qml"
    })

    // ---- opening / closing ----
    function open(name, cy) {
        if (!files[name]) return;
        closeTimer.stop();
        anchorY = cy;
        shown = name;
        current = name;
    }

    function close() {
        closeTimer.stop();
        current = "";
    }

    // click on a rail button: open, or close if it is already open
    function toggle(name, cy) {
        if (current === name) close();
        else open(name, cy);
    }

    // pointer left a button or the panel: close shortly unless the pointer reaches the other one
    function scheduleClose() { if (current !== "") closeTimer.restart(); }
    function cancelClose() { closeTimer.stop(); }

    Timer {
        id: closeTimer
        interval: 350
        onTriggered: if (!root.sticky) root.close()
    }

    // ---- size ----
    readonly property real targetW: loader.item ? loader.item.implicitWidth + pad * 2 : 0
    readonly property real targetH: loader.item ? loader.item.implicitHeight + pad * 2 : 0

    // animated, but they snap while the panel is closed (so it never glides in from its old spot)
    property real pw: targetW
    property real ph: targetH
    Behavior on pw { enabled: root.reveal > 0.02; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Behavior on ph { enabled: root.reveal > 0.02; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    // top of the panel body: centred on the button, clamped to the straight part of the wall
    readonly property real wantY: anchorY - ph / 2
    readonly property real minTop: inset + (attached ? shape.f : 0)
    readonly property real maxTop: Math.max(minTop, height - inset - (attached ? shape.f : 0) - ph)
    property real py: Math.max(minTop, Math.min(maxTop, wantY))
    Behavior on py { enabled: root.reveal > 0.02; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    property real reveal: expanded ? 1 : 0
    Behavior on reveal { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

    // once fully closed, unload the panel (stops its timers and processes)
    onRevealChanged: if (reveal < 0.001 && current === "") shown = ""

    // ---- drawing ----
    // The panel is wiped out of the rail: this item clips the full-size shape and grows rightwards.
    Item {
        id: wipe
        x: root.wallX - shape.overlap
        y: root.py - shape.bodyY
        width: Math.round(shape.width * root.reveal)
        height: shape.height
        clip: true
        visible: root.reveal > 0.001

        // Track the complete revealed surface, including the join and the animated edge.
        // Tracking only the content rectangle left a dead strip during the rail-to-panel
        // pointer handoff, so the rail's close timer could fire while entering a panel.
        HoverHandler {
            onHoveredChanged: if (hovered) root.cancelClose(); else root.scheduleClose()
        }

        PopoutShape {
            id: shape
            bodyW: root.pw
            bodyH: root.ph
            fillet: root.fillet
            corner: root.corner
            attached: root.attached
        }

        // the part that takes input and hover (not the empty corners next to the fillets)
        Item {
            id: bodyArea
            x: shape.bodyX
            y: shape.bodyY
            width: Math.max(0, Math.min(root.pw, wipe.width - shape.bodyX))
            height: root.ph

        }

        Item {
            x: shape.bodyX
            y: shape.bodyY
            width: root.pw
            height: root.ph
            opacity: Math.max(0, (root.reveal - 0.35) / 0.65)

            Loader {
                id: loader
                x: root.pad
                y: root.pad
                active: root.shown !== ""
                source: root.files[root.shown] ?? ""
                onStatusChanged: {
                    if (status === Loader.Error)
                        console.warn("strawhat: panel failed to load:", root.shown, source);
                }
            }

            Connections {
                target: loader.item
                ignoreUnknownSignals: true
                function onCloseRequested() { root.close(); }
                function onOpenPanel(name) { root.open(name, root.anchorY); }
            }
        }
    }
}
