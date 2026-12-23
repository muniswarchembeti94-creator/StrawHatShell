import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme" as ZTheme
import "../services" as Services

// Floating bar at the center of the screen to choose the shell style.
// Opens with:  qs ipc call style toggle   (arrows or 1-3 to choose, Enter to apply, Esc to close)
Scope {
    id: root

    function screensToShow() {
        const all = Quickshell.screens
        return all
    }

    Variants {
        model: Services.Style.pickerOpen ? root.screensToShow() : []

        PanelWindow {
            id: win

            required property var modelData
            screen: modelData

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "shell-style"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            property int sel: 0
            property real shown: 0

            Component.onCompleted: {
                for (let i = 0; i < Services.Style.styles.length; i++)
                    if (Services.Style.styles[i].id === Services.Style.current) sel = i
                intro.start()
                keys.forceActiveFocus()
            }

            NumberAnimation {
                id: intro
                target: win
                property: "shown"
                from: 0
                to: 1
                duration: 320
                easing.type: Easing.OutCubic
            }

            function move(d) {
                let n = sel
                for (let k = 0; k < Services.Style.styles.length; k++) {
                    n = (n + d + Services.Style.styles.length) % Services.Style.styles.length
                    if (Services.Style.styles[n].ready) { sel = n; return }
                }
            }

            function pick(i) {
                if (!Services.Style.styles[i].ready) return
                sel = i
                Services.Style.set(Services.Style.styles[i].id)
                closeTimer.restart()
            }

            Timer {
                id: closeTimer
                interval: 380
                onTriggered: Services.Style.pickerOpen = false
            }

            // Outside the bar: click to close
            MouseArea {
                anchors.fill: parent
                onClicked: Services.Style.pickerOpen = false
            }

            Item {
                id: keys
                anchors.fill: parent
                focus: true

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) Services.Style.pickerOpen = false
                    else if (event.key === Qt.Key_Left) win.move(-1)
                    else if (event.key === Qt.Key_Right) win.move(1)
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) win.pick(win.sel)
                    else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_3) win.pick(event.key - Qt.Key_1)
                    else return
                    event.accepted = true
                }
            }

            // ---------- The floating bar ----------
            Rectangle {
                id: card

                anchors.centerIn: parent
                width: Services.Style.styles.length * 190 + (Services.Style.styles.length - 1) * 14 + 40
                height: 238
                radius: 30
                color: Qt.rgba(ZTheme.Theme.island.r, ZTheme.Theme.island.g, ZTheme.Theme.island.b, 0.96)
                border.width: 1
                border.color: ZTheme.Theme.border
                opacity: win.shown
                scale: 0.94 + 0.06 * win.shown

                MouseArea { anchors.fill: parent }   // clicks inside do not close

                Text {
                    x: 24; y: 16
                    text: "Style"
                    color: ZTheme.Theme.foreground
                    font.family: ZTheme.Theme.fontFamily
                    font.pixelSize: 14
                    font.bold: true
                }

                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 24
                    y: 18
                    text: "← →  Enter  ·  Esc"
                    color: ZTheme.Theme.muted
                    font.family: ZTheme.Theme.fontFamily
                    font.pixelSize: 11
                }

                Row {
                    x: 20; y: 46
                    spacing: 14

                    Repeater {
                        model: Services.Style.styles

                        delegate: Rectangle {
                            id: opt

                            required property var modelData
                            required property int index

                            readonly property bool chosen: win.sel === index
                            readonly property bool current: Services.Style.current === modelData.id

                            width: 190
                            height: 172
                            radius: 20
                            color: optMouse.containsMouse && modelData.ready ? ZTheme.Theme.islandHover : ZTheme.Theme.surfaceSoft
                            border.width: chosen ? 2 : 1
                            border.color: chosen ? ZTheme.Theme.accent : ZTheme.Theme.border
                            opacity: modelData.ready ? 1 : 0.45
                            Behavior on color { ColorAnimation { duration: 120 } }
                            Behavior on border.color { ColorAnimation { duration: 140 } }

                            // Drawn preview
                            Rectangle {
                                x: 10; y: 10
                                width: parent.width - 20
                                height: 100
                                radius: 12
                                color: ZTheme.Theme.mix(ZTheme.Theme.island, ZTheme.Theme.foreground, 0.05)
                                clip: true

                                // island: three centered pills
                                Row {
                                    visible: false
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: 9
                                    spacing: 5
                                    Rectangle { width: 14; height: 14; radius: 7; color: ZTheme.Theme.island; border.width: 1; border.color: ZTheme.Theme.border }
                                    Rectangle { width: 34; height: 14; radius: 7; color: ZTheme.Theme.island; border.width: 1; border.color: ZTheme.Theme.border }
                                    Rectangle { width: 14; height: 14; radius: 7; color: ZTheme.Theme.island; border.width: 1; border.color: ZTheme.Theme.border }
                                }

                                // classic: full-width bar with three groups
                                Item {
                                    visible: opt.modelData.id === "horizontal"
                                    anchors.fill: parent

                                    Rectangle {
                                        width: parent.width
                                        height: 22
                                        color: ZTheme.Theme.island
                                    }
                                    Rectangle { x: 6; y: 4; width: 14; height: 14; radius: 7; color: ZTheme.Theme.surfaceSoft }
                                    Rectangle { x: 24; y: 5; width: 24; height: 12; radius: 6; color: ZTheme.Theme.surfaceSoft }
                                    Row {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        y: 8
                                        spacing: 3
                                        Rectangle { width: 5; height: 5; radius: 2.5; color: ZTheme.Theme.foreground }
                                        Rectangle { width: 16; height: 5; radius: 2.5; color: ZTheme.Theme.accent }
                                        Rectangle { width: 5; height: 5; radius: 2.5; color: ZTheme.Theme.muted }
                                    }
                                    Rectangle { x: parent.width - 6 - width; y: 5; width: 36; height: 12; radius: 6; color: ZTheme.Theme.surfaceSoft }
                                }

                                // dashboard: a small pill and a large grid below
                                Item {
                                    visible: opt.modelData.id === "dashboard"
                                    anchors.fill: parent

                                    Rectangle {
                                        x: (parent.width - 28) / 2; y: 6
                                        width: 28; height: 8; radius: 4
                                        color: ZTheme.Theme.island
                                    }
                                    Rectangle { x: 8; y: 20; width: 22; height: 70; radius: 6; color: ZTheme.Theme.surfaceSoft }
                                    Rectangle { x: 34; y: 20; width: 74; height: 11; radius: 5; color: ZTheme.Theme.surfaceSoft }
                                    Rectangle { x: 34; y: 35; width: 74; height: 7; radius: 3.5; color: ZTheme.Theme.accent }
                                    Rectangle { x: 34; y: 46; width: 34; height: 44; radius: 5; color: ZTheme.Theme.surfaceSoft }
                                    Rectangle { x: 72; y: 46; width: 36; height: 44; radius: 5; color: ZTheme.Theme.surfaceSoft }
                                    Rectangle { x: parent.width - 22; y: 20; width: 14; height: 70; radius: 6; color: ZTheme.Theme.surfaceSoft }
                                }

                                // vertical: bar flush on the left, thin frame, a panel attached to the bar
                                Item {
                                    visible: opt.modelData.id === "vertical"
                                    anchors.fill: parent

                                    Rectangle { anchors.fill: parent; color: ZTheme.Theme.island }
                                    Rectangle {
                                        x: 16; y: 4
                                        width: parent.width - 20; height: parent.height - 8
                                        radius: 10
                                        color: ZTheme.Theme.mix(ZTheme.Theme.island, ZTheme.Theme.foreground, 0.05)
                                    }
                                    Rectangle { x: 0; y: 28; width: 54; height: 44; radius: 9; color: ZTheme.Theme.island }
                                    Column {
                                        x: 4; y: 8
                                        spacing: 5
                                        Rectangle { width: 8; height: 8; radius: 4; color: ZTheme.Theme.surfaceSoft }
                                        Rectangle { width: 8; height: 8; radius: 4; color: ZTheme.Theme.accent }
                                        Rectangle { width: 8; height: 8; radius: 4; color: ZTheme.Theme.surfaceSoft }
                                    }
                                    Rectangle { x: 14; y: 36; width: 34; height: 8; radius: 4; color: ZTheme.Theme.surfaceSoft }
                                    Rectangle { x: 14; y: 50; width: 22; height: 8; radius: 4; color: ZTheme.Theme.accent }
                                }
                            }

                            Text {
                                x: 14; y: 120
                                text: opt.modelData.name
                                color: ZTheme.Theme.foreground
                                font.family: ZTheme.Theme.fontFamily
                                font.pixelSize: 13
                                font.bold: true
                            }

                            Text {
                                x: 14; y: 140
                                text: opt.current ? "In use" : opt.modelData.hint
                                color: opt.current ? ZTheme.Theme.accent : ZTheme.Theme.muted
                                font.family: ZTheme.Theme.fontFamily
                                font.pixelSize: 11
                            }

                            MouseArea {
                                id: optMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: opt.modelData.ready ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onEntered: if (opt.modelData.ready) win.sel = opt.index
                                onClicked: win.pick(opt.index)
                            }
                        }
                    }
                }
            }
        }
    }
}

