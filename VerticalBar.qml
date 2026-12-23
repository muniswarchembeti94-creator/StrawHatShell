// StrawHat vertical shell
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services as Zeno
import qs.widgets as ZenoWidgets

// Vertical layout, one per screen.
//
// One window covers the whole screen and draws the frame, the rail and the popouts. Only the
// rail and the open popout take input (see `mask`); everything else falls through to the
// windows underneath. Four invisible 1px windows reserve the work area for niri.
Scope {
    id: root

    required property var modelData

    // look
    // Keep the rail deliberately narrow; popouts are staged beside it and never
    // participate in this width.
    readonly property int railW: 50
    readonly property int frameEdge: 7
    readonly property int holeRadius: 24
    readonly property bool popoutsAttached: true
    property bool railPointerHeld: false

    // StrawHat's root EdgeReserve adapter names this property `side` (upstream
    // EdgeReserve calls it `edge`). Keep the host API used by this shell.
    EdgeReserve { screen: root.modelData; side: "left";   size: root.railW }
    EdgeReserve { screen: root.modelData; side: "top";    size: root.frameEdge }
    EdgeReserve { screen: root.modelData; side: "right";  size: root.frameEdge }
    EdgeReserve { screen: root.modelData; side: "bottom"; size: root.frameEdge }

    PanelWindow {
        id: win
        screen: root.modelData

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }

        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: -1      // cover the whole screen, ignoring the zones reserved above

        // not matched by the "strawhat" layer-rule in the niri config (it would blur and round the whole screen)
        WlrLayershell.namespace: "hat:rail"
        // only while something that types is open (clipboard search, Wi-Fi password, old clipboard menu)
        readonly property bool typeToLaunch: Zeno.Compositor.emptyDesktop(root.modelData.name)
        readonly property bool wantsExclusiveKeyboard: win.typeToLaunch
            || legacyPopouts.wantsKeyboard || zenoPopouts.wantsKeyboard

        WlrLayershell.keyboardFocus: win.wantsExclusiveKeyboard ? WlrKeyboardFocus.Exclusive
            : (zenoPopouts.needsKeyboard ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None)

        mask: Region {
            Region { item: rail }
            Region { item: legacyPopouts.maskItem }
            Region { item: zenoPopouts.maskItem }
            Region { item: dismiss }
        }

        // Match ZenoShell's side layout: on an empty desktop, printable typing
        // starts the existing launcher. The full-screen catcher exists only
        // while a panel is open, and clicks outside it dismiss the panel.
        Item {
            id: typer
            anchors.fill: parent
            focus: true
            Component.onCompleted: if (win.typeToLaunch && !Zeno.UiState.launcherOpen) forceActiveFocus()

            Keys.onPressed: event => {
                if (zenoPopouts.expanded && event.key === Qt.Key_Escape) {
                    zenoPopouts.close()
                    event.accepted = true
                    return
                }
                const mods = event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)
                const value = event.text
                if (!win.typeToLaunch || Zeno.UiState.launcherOpen || mods !== 0
                    || value.length !== 1 || value < " " || value === " " || value === "\u007f") return

                Zeno.UiState.launcherInitial = value
                Zeno.UiState.launcherScreen = root.modelData.name
                Zeno.UiState.launcherCentered = false
                Zeno.UiState.powerOpen = false
                Zeno.UiState.launcherOpen = true
                event.accepted = true
            }
        }

        onTypeToLaunchChanged: if (typeToLaunch && !Zeno.UiState.launcherOpen) typer.forceActiveFocus()

        Item {
            id: dismiss
            z: -1
            width: (zenoPopouts.expanded || legacyPopouts.expanded) ? parent.width : 0
            height: (zenoPopouts.expanded || legacyPopouts.expanded) ? parent.height : 0
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    zenoPopouts.close()
                    legacyPopouts.close()
                }
            }
        }

        ScreenFrame {
            anchors.fill: parent
            railW: root.railW
            edge: root.frameEdge
            radius: root.holeRadius
        }

        // One continuous dark glass capsule behind all rail controls.
        Rectangle {
            x: 3
            y: 3
            width: root.railW - 6
            height: parent.height - 6
            radius: width / 2
            color: "#000000"
        }

        PopoutHost {
            id: legacyPopouts
            anchors.fill: parent
            wallX: root.railW
            inset: root.frameEdge + root.holeRadius
            attached: root.popoutsAttached
        }

        ZenoWidgets.Popouts {
            id: zenoPopouts
            anchors.fill: parent
            barW: root.railW
            edge: root.frameEdge
            stageH: parent.height
            screenName: root.modelData.name
            railHovered: rail.hovered
        }

        Rail {
            id: rail
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
            }
            width: root.railW
            outputName: root.modelData.name
            current: {
                if (zenoPopouts.current === "") return legacyPopouts.current
                const names = { quick: "quick", launcher: "launcher", media: "music", tools: "system", wifi: "network",
                                sound: "audio", display: "display", bluetooth: "bluetooth" }
                return names[zenoPopouts.current] || zenoPopouts.current
            }

            onRequest: (name, cy) => {
                const legacyPanels = { screen: true, timer: true, quickmenu: true, clipboard: true, battery: true }
                if (legacyPanels[name]) {
                    zenoPopouts.close()
                    legacyPopouts.toggle(name, cy)
                    return
                }
                const pages = { music: "media", calendar: "calendar", wifi: "wifi",
                                bluetooth: "bluetooth", audio: "sound", display: "display" }
                const page = pages[name] || (name === "quick" ? "quick" : undefined)
                if (page !== undefined) {
                    legacyPopouts.close()
                    if (zenoPopouts.current === page) zenoPopouts.close()
                    else zenoPopouts.activate(page, cy)
                } else {
                    zenoPopouts.close()
                    legacyPopouts.toggle(name, cy)
                }
            }
            onPeek: (name, cy) => {
                if (Zeno.UiState.launcherCentered && Zeno.UiState.launcherOpen) return
                const legacyPanels = { screen: true, timer: true, quickmenu: true, clipboard: true, battery: true }
                if (legacyPanels[name]) {
                    legacyPopouts.open(name, cy)
                    return
                }
                const pages = { quick: "quick", launcher: "launcher", music: "media", calendar: "calendar", wifi: "wifi",
                                bluetooth: "bluetooth", audio: "sound", display: "display" }
                zenoPopouts.hoverOpen(pages[name] || name, cy)
            }
            onUnpeek: zenoPopouts.hoverCancel()
            onHold: {
                root.railPointerHeld = true
                legacyPopouts.cancelClose()
            }
            onRelease: {
                root.railPointerHeld = false
                legacyPopouts.scheduleClose()
            }
        }

        Connections {
            target: zenoPopouts
            function onExpandedChanged() {
                if (!zenoPopouts.expanded && win.typeToLaunch && !Zeno.UiState.launcherOpen)
                    Qt.callLater(() => typer.forceActiveFocus())
            }
        }
    }
}
