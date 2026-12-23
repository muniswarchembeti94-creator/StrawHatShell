// StrawHat vertical shell
import QtQuick
import QtQuick.Shapes
import qs.services as Services

// Timer, stopwatch and pomodoro popout.
//
// All state (timer duration / end instant / paused / done, stopwatch elapsed / laps, pomodoro
// phase / sessions / settings) lives in the Chrono service, which drives all three from one
// tick. Closing and reopening this panel never touches a running mode, and switching tabs only
// changes what is shown: it never starts, stops or resets anything. Countdowns come from
// absolute end times, so they cannot drift. Completion notifications are sent by Chrono.
// The only direct writes from here are timerTotal / timerLeftMs / timerDone when the timer
// duration is edited.
Item {
    id: root

    implicitWidth: 264
    implicitHeight: col.implicitHeight

    readonly property bool sticky: true
    signal closeRequested()

    // Local palette (the gold family BatteryPanel already uses). The surface behind is pure
    // black (PopoutShape.fillColor); the global Theme is deliberately not involved.
    readonly property color gold: "#e4b15a"
    readonly property color softGold: "#f2d79a"      // pomodoro breaks
    readonly property color ink: "#f4ecdf"
    readonly property color muted: "#d4c6ae"
    readonly property color textOnGold: "#14100a"

    readonly property int ringSize: 160
    readonly property int lowerH: 92

    property string mode: "timer"          // timer | stopwatch | pomodoro
    readonly property bool isTimer: mode === "timer"
    readonly property bool isStopwatch: mode === "stopwatch"
    readonly property bool isPomo: mode === "pomodoro"
    readonly property int tabIndex: isTimer ? 0 : (isStopwatch ? 1 : 2)

    // ---------------- timer state, derived from Chrono ----------------
    readonly property int totalSec: Services.Chrono.timerTotal
    readonly property int hours: Math.floor(totalSec / 3600)
    readonly property int minutes: Math.floor((totalSec % 3600) / 60)
    readonly property int seconds: totalSec % 60

    readonly property bool paused: !Services.Chrono.timerRunning && !Services.Chrono.timerDone
        && Services.Chrono.timerLeftMs > 0
        && Services.Chrono.timerLeftMs < Services.Chrono.timerTotal * 1000

    // idle | running | paused | done
    readonly property string phase: Services.Chrono.timerRunning ? "running"
        : (Services.Chrono.timerDone ? "done" : (paused ? "paused" : "idle"))
    readonly property bool editable: phase === "idle" || phase === "done"

    readonly property real progress: Services.Chrono.timerTotal > 0
        ? Math.max(0, Math.min(1, Services.Chrono.timerRemainingMs / (Services.Chrono.timerTotal * 1000)))
        : 0

    readonly property string primaryLabel: phase === "running" ? "Pause"
        : (phase === "paused" ? "Resume" : (phase === "done" ? "Restart" : "Start"))

    readonly property string timerCaption: phase === "running"
        ? "Ends " + Qt.formatTime(new Date(Services.Chrono.timerEnd), "hh:mm")
        : (phase === "paused" ? "of " + Services.Chrono.fmtTimer(totalSec * 1000)
        : (phase === "done" ? Services.Chrono.fmtTimer(totalSec * 1000) + " elapsed" : ""))

    // ---------------- stopwatch state, derived from Chrono ----------------
    // idle | running | paused
    readonly property string swPhase: Services.Chrono.swRunning ? "running"
        : (Services.Chrono.swElapsedMs > 0 ? "paused" : "idle")
    readonly property int lapCount: Services.Chrono.laps.length
    readonly property real lapNowMs: Services.Chrono.swMs
        - (lapCount > 0 ? Services.Chrono.laps[lapCount - 1] : 0)
    readonly property string swCaption: swPhase === "idle" ? ""
        : "Lap " + (lapCount + 1) + " \u00B7 " + Services.Chrono.fmtSw(lapNowMs)

    // ---------------- pomodoro state, derived from Chrono ----------------
    readonly property string pPhase: Services.Chrono.pomoPhase          // focus | short | long
    // idle | running | paused
    readonly property string pState: Services.Chrono.pomoRunning ? "running"
        : (Services.Chrono.pomoPaused ? "paused" : "idle")
    readonly property real pProgress: Services.Chrono.pomoTotal > 0
        ? Math.max(0, Math.min(1, Services.Chrono.pomoRemainingMs / (Services.Chrono.pomoTotal * 1000)))
        : 0
    readonly property string pPhaseLabel: pPhase === "focus" ? "FOCUS"
        : (pPhase === "short" ? "SHORT BREAK" : "LONG BREAK")
    // nothing to reset: first focus phase, untouched, no sessions
    readonly property bool pFresh: pState === "idle" && pPhase === "focus"
        && Services.Chrono.pomoSessions === 0
    readonly property string pCaption: pState === "running"
        ? "Ends " + Qt.formatTime(new Date(Services.Chrono.pomoEnd), "hh:mm")
        : (pState === "paused" ? "of " + Services.Chrono.fmtTimer(Services.Chrono.pomoTotal * 1000)
        : (Services.Chrono.pomoLastDone === "focus"
            ? (Services.Chrono.pomoNextPhase === "long" ? "Long break ready" : "Break ready")
            : (Services.Chrono.pomoLastDone !== "" ? "Ready to focus" : "")))

    // ring / button tint: gold for focus, a paler gold for breaks
    readonly property color accentNow: isPomo && pPhase !== "focus" ? softGold : gold

    // ---------------- what the shared dial shows ----------------
    readonly property string dialText: isTimer ? Services.Chrono.timerText
        : (isStopwatch ? Services.Chrono.swText : Services.Chrono.pomoText)
    readonly property real dialProgress: isTimer ? progress
        : (isStopwatch ? (Services.Chrono.swMs % 60000) / 60000 : pProgress)
    readonly property bool dialDim: isTimer ? phase === "paused"
        : (isStopwatch ? swPhase === "paused" : pState === "paused")
    readonly property bool dialDone: isTimer && phase === "done"
    readonly property string dialCaption: isTimer ? timerCaption : (isStopwatch ? swCaption : pCaption)

    readonly property string headTitle: isTimer ? "Timer" : (isStopwatch ? "Stopwatch" : "Pomodoro")
    readonly property bool headActive: isTimer ? phase !== "idle"
        : (isStopwatch ? swPhase !== "idle" : pState !== "idle")
    readonly property string headLabel: isTimer
        ? (phase === "running" ? "RUNNING" : (phase === "paused" ? "PAUSED"
            : (phase === "done" ? "TIME'S UP" : (totalSec > 0 ? "READY" : "SET A TIME"))))
        : (isStopwatch
            ? (swPhase === "running" ? "RUNNING" : (swPhase === "paused" ? "PAUSED" : "READY"))
            : (pState === "running" ? "RUNNING" : (pState === "paused" ? "PAUSED" : "READY")))

    // pulses while the timer is done
    property real pulse: 0
    SequentialAnimation on pulse {
        running: root.dialDone
        loops: Animation.Infinite
        NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
        NumberAnimation { to: 0; duration: 700; easing.type: Easing.InOutSine }
        onRunningChanged: if (!running) root.pulse = 0
    }

    // Reopen on the mode that is in use: the timer wins, then the stopwatch, then the pomodoro.
    Component.onCompleted: {
        const timerActive = Services.Chrono.timerRunning || Services.Chrono.timerDone || root.paused
        const swActive = Services.Chrono.swRunning || Services.Chrono.swElapsedMs > 0
        const pomoActive = Services.Chrono.pomoRunning || Services.Chrono.pomoPaused
        if (!timerActive && swActive) root.mode = "stopwatch"
        else if (!timerActive && pomoActive) root.mode = "pomodoro"
    }

    // ---------------- actions ----------------
    function setDuration(sec) {
        sec = Math.max(0, Math.min(359999, Math.round(sec)))
        Services.Chrono.timerTotal = sec
        Services.Chrono.timerLeftMs = sec * 1000
        Services.Chrono.timerDone = false
    }

    function adjust(unit, delta) {
        if (!editable) return
        let h = hours, m = minutes, s = seconds
        if (unit === "h") h = Math.max(0, Math.min(99, h + delta))
        else if (unit === "m") m = (m + delta + 60) % 60
        else s = (s + delta + 60) % 60
        setDuration(h * 3600 + m * 60 + s)
    }

    // ---------------- inline components ----------------
    // Inline components cannot see the ids of this file, so everything they need comes in
    // through properties.

    // One stepper column: chevron, value, chevron, label.
    component Unit: Item {
        id: u
        property string label: ""
        property int value: 0
        property bool editable: false
        property color accent: "#e4b15a"
        property color ink: "#f4ecdf"
        property color muted: "#d4c6ae"
        property int dir: 0
        signal step(int delta)

        width: 64
        height: 92

        function press(d) {
            u.dir = d
            u.step(d)
            rep.interval = 380
            rep.restart()
        }
        function release() { rep.stop() }
        onEditableChanged: if (!editable) rep.stop()

        // hold a chevron to repeat
        Timer {
            id: rep
            repeat: true
            onTriggered: { rep.interval = 70; u.step(u.dir) }
        }

        HoverHandler { id: hov }

        // mouse wheel / touchpad: one step per wheel notch, so a touchpad does not race
        WheelHandler {
            property real acc: 0
            onWheel: event => {
                if (!u.editable) return
                acc += event.angleDelta.y
                while (acc >= 120) { u.step(1); acc -= 120 }
                while (acc <= -120) { u.step(-1); acc += 120 }
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: 14
            color: u.accent
            opacity: u.editable && hov.hovered ? 0.08 : 0
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }

        Column {
            anchors.centerIn: parent
            spacing: 0

            Item {
                width: u.width; height: 22
                opacity: u.editable ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 140 } }
                Text {
                    anchors.centerIn: parent
                    text: "\u25B2"
                    font.pixelSize: 9
                    color: upArea.containsMouse ? u.accent : u.muted
                }
                MouseArea {
                    id: upArea
                    anchors.fill: parent
                    enabled: u.editable
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPressed: u.press(1)
                    onReleased: u.release()
                    onCanceled: u.release()
                }
            }

            Text {
                width: u.width
                horizontalAlignment: Text.AlignHCenter
                text: (u.value < 10 ? "0" : "") + u.value
                font.pixelSize: 28
                font.weight: Font.Medium
                color: u.editable ? u.ink : u.muted
                opacity: u.editable ? 1 : 0.55
            }

            Item {
                width: u.width; height: 22
                opacity: u.editable ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 140 } }
                Text {
                    anchors.centerIn: parent
                    text: "\u25BC"
                    font.pixelSize: 9
                    color: downArea.containsMouse ? u.accent : u.muted
                }
                MouseArea {
                    id: downArea
                    anchors.fill: parent
                    enabled: u.editable
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPressed: u.press(-1)
                    onReleased: u.release()
                    onCanceled: u.release()
                }
            }

            Text {
                width: u.width
                horizontalAlignment: Text.AlignHCenter
                text: u.label
                font.pixelSize: 10
                color: u.muted
                opacity: 0.7
            }
        }
    }

    // Labelled on/off switch, the same size and rhythm as a Unit.
    component AutoCell: Item {
        id: a
        property string label: ""
        property bool checked: false
        property color accent: "#e4b15a"
        property color muted: "#d4c6ae"
        signal flipped()

        width: 56
        height: 92

        HoverHandler { id: aHov }

        Rectangle {
            anchors.fill: parent
            radius: 14
            color: a.accent
            opacity: aHov.hovered ? 0.08 : 0
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }

        Rectangle {
            x: (a.width - width) / 2
            y: 28
            width: 38
            height: 22
            radius: 11
            color: a.checked ? a.accent : Qt.rgba(1, 1, 1, 0.12)
            Behavior on color { ColorAnimation { duration: 140 } }

            Rectangle {
                y: 3
                x: a.checked ? parent.width - width - 3 : 3
                width: 16
                height: 16
                radius: 8
                color: a.checked ? "#14100a" : a.muted
                Behavior on x { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            }
        }

        Text {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 2
            width: a.width
            horizontalAlignment: Text.AlignHCenter
            text: a.label
            font.pixelSize: 10
            color: a.muted
            opacity: 0.7
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: a.flipped()
        }
    }

    // Pill button. `primary` is the gold one.
    component Btn: Item {
        id: b
        property string label: ""
        property bool primary: false
        property bool usable: true
        property color accent: "#e4b15a"
        property color ink: "#f4ecdf"
        property color textOnGold: "#14100a"
        signal clicked()

        width: 90
        height: 46

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: b.primary
                ? (area.pressed ? Qt.darker(b.accent, 1.12)
                    : (area.containsMouse && b.usable ? Qt.lighter(b.accent, 1.1) : b.accent))
                : (area.containsMouse && b.usable ? Qt.rgba(1, 1, 1, 0.13) : Qt.rgba(1, 1, 1, 0.07))
            opacity: b.usable ? 1 : 0.3
            scale: area.pressed && b.usable ? 0.97 : 1
            Behavior on color { ColorAnimation { duration: 110 } }
            Behavior on scale { NumberAnimation { duration: 90 } }
            Behavior on opacity { NumberAnimation { duration: 120 } }

            Text {
                anchors.centerIn: parent
                text: b.label
                color: b.primary ? b.textOnGold : b.ink
                font.pixelSize: 14
                font.weight: b.primary ? Font.DemiBold : Font.Medium
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            enabled: b.usable
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: b.clicked()
        }
    }

    // ---------------- layout ----------------
    Column {
        id: col
        width: parent.width
        spacing: 12

        // ---- header ----
        Item {
            width: parent.width
            height: 28

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.headTitle
                color: root.ink
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6; height: 6; radius: 3
                    color: root.headActive ? root.accentNow : root.muted
                    opacity: root.headActive ? 1 : 0.5
                    Behavior on color { ColorAnimation { duration: 140 } }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.headLabel
                    color: root.headActive ? root.accentNow : root.muted
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 1
                }
            }
        }

        // ---- mode tabs ----
        Item {
            id: tabs
            width: parent.width
            height: 34

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: Qt.rgba(1, 1, 1, 0.06)
            }

            Rectangle {
                y: 3
                height: parent.height - 6
                width: parent.width / 3 - 6
                radius: height / 2
                x: root.tabIndex * (parent.width / 3) + 3
                color: Qt.rgba(root.gold.r, root.gold.g, root.gold.b, 0.16)
                Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            }

            Repeater {
                model: [
                    { key: "timer", label: "Timer" },
                    { key: "stopwatch", label: "Stopwatch" },
                    { key: "pomodoro", label: "Pomodoro" }
                ]
                delegate: Item {
                    id: tab
                    required property var modelData
                    required property int index
                    x: index * tabs.width / 3
                    width: tabs.width / 3
                    height: tabs.height

                    readonly property bool selected: root.mode === modelData.key
                    // this mode is counting in the background
                    readonly property bool busy: modelData.key === "timer" ? Services.Chrono.timerRunning
                        : (modelData.key === "stopwatch" ? Services.Chrono.swRunning : Services.Chrono.pomoRunning)

                    Row {
                        anchors.centerIn: parent
                        spacing: 5
                        Text {
                            text: tab.modelData.label
                            color: tab.selected ? root.gold : (tabArea.containsMouse ? root.ink : root.muted)
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: tab.busy && !tab.selected
                            width: 5; height: 5; radius: 2.5
                            color: root.gold
                        }
                    }

                    MouseArea {
                        id: tabArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.mode = tab.modelData.key
                    }
                }
            }
        }

        // ---- dial + lower area (same height in every mode) ----
        Item {
            id: stage
            width: parent.width
            height: root.ringSize + 12 + root.lowerH

            // smoothed ring fill (the service ticks at 10 Hz); not smoothed for the stopwatch,
            // whose ring wraps back to empty every minute
            property real shown: root.dialProgress
            Behavior on shown {
                enabled: !root.isStopwatch
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }

            Item {
                id: ring
                width: root.ringSize
                height: root.ringSize
                x: (stage.width - width) / 2
                opacity: root.dialDim ? 0.55 : 1
                Behavior on opacity { NumberAnimation { duration: 160 } }

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    // track
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: Qt.rgba(root.accentNow.r, root.accentNow.g, root.accentNow.b, 0.13 + 0.22 * root.pulse)
                        strokeWidth: 6
                        PathAngleArc {
                            centerX: root.ringSize / 2; centerY: root.ringSize / 2
                            radiusX: root.ringSize / 2 - 3; radiusY: root.ringSize / 2 - 3
                            startAngle: -90; sweepAngle: 359.99
                        }
                    }

                    // timer / pomodoro: time remaining; stopwatch: seconds into the current minute
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: stage.shown > 0.003 ? root.accentNow : "transparent"
                        strokeWidth: 6
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: root.ringSize / 2; centerY: root.ringSize / 2
                            radiusX: root.ringSize / 2 - 3; radiusY: root.ringSize / 2 - 3
                            startAngle: -90; sweepAngle: 359.99 * stage.shown
                        }
                    }
                }
            }

            // pomodoro: current phase, inside the ring above the digits
            Text {
                opacity: root.isPomo ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: 140 } }
                text: root.pPhaseLabel
                color: root.accentNow
                font.pixelSize: 11
                font.bold: true
                font.letterSpacing: 1.6
                x: (stage.width - width) / 2
                y: 28
            }

            // Digits sit in fixed-width cells so the time does not jitter as it changes.
            Row {
                id: digits
                readonly property real fs: root.dialText.length > 7 ? 28 : (root.dialText.length > 5 ? 32 : 42)
                x: (stage.width - width) / 2
                y: (root.ringSize - height) / 2 - 8
                opacity: root.dialDim ? 0.6 : (root.dialDone ? 0.55 + 0.45 * root.pulse : 1)

                Repeater {
                    model: root.dialText.length
                    delegate: Item {
                        required property int index
                        readonly property string ch: root.dialText.charAt(index)
                        width: (ch === ":" || ch === ".") ? digits.fs * 0.34 : digits.fs * 0.6
                        height: digits.fs * 1.2
                        Text {
                            anchors.centerIn: parent
                            text: parent.ch
                            color: root.dialDone ? root.gold : root.ink
                            font.pixelSize: digits.fs
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            Text {
                id: caption
                text: root.dialCaption
                color: root.muted
                font.pixelSize: 11
                opacity: text === "" ? 0 : 0.85
                x: (stage.width - width) / 2
                y: digits.y + digits.height + 2
            }

            // pomodoro: completed sessions in this cycle, e.g. 2/4
            Row {
                opacity: root.isPomo ? 1 : 0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: 140 } }
                spacing: 8
                x: (stage.width - width) / 2
                y: 119

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 7

                    Repeater {
                        model: Services.Chrono.pomoCycle
                        delegate: Item {
                            id: dot
                            required property int index
                            readonly property bool done: index < Services.Chrono.pomoSessions
                            readonly property bool current: !done && index === Services.Chrono.pomoSessions
                                && root.pPhase === "focus"
                            width: 8
                            height: 8

                            Rectangle {
                                anchors.fill: parent
                                radius: 4
                                color: dot.done ? root.gold : "transparent"
                                border.width: dot.done ? 0 : 1
                                border.color: dot.current ? root.gold : Qt.rgba(1, 1, 1, 0.22)
                                Behavior on color { ColorAnimation { duration: 160 } }
                            }
                        }
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Services.Chrono.pomoSessions + "/" + Services.Chrono.pomoCycle
                    color: root.muted
                    font.pixelSize: 11
                }
            }

            // ---- lower area ----
            Item {
                id: lower
                y: root.ringSize + 12
                width: parent.width
                height: root.lowerH

                // timer: set hours / minutes / seconds
                Item {
                    anchors.fill: parent
                    opacity: root.isTimer ? 1 : 0
                    visible: opacity > 0.01
                    Behavior on opacity { NumberAnimation { duration: 140 } }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 10

                        Unit {
                            label: "hours"; value: root.hours; editable: root.editable
                            accent: root.gold; ink: root.ink; muted: root.muted
                            onStep: d => root.adjust("h", d)
                        }
                        Unit {
                            label: "min"; value: root.minutes; editable: root.editable
                            accent: root.gold; ink: root.ink; muted: root.muted
                            onStep: d => root.adjust("m", d)
                        }
                        Unit {
                            label: "sec"; value: root.seconds; editable: root.editable
                            accent: root.gold; ink: root.ink; muted: root.muted
                            onStep: d => root.adjust("s", d)
                        }
                    }
                }

                // stopwatch: laps, newest first
                Item {
                    anchors.fill: parent
                    opacity: root.isStopwatch ? 1 : 0
                    visible: opacity > 0.01
                    Behavior on opacity { NumberAnimation { duration: 140 } }

                    Text {
                        visible: root.lapCount === 0
                        anchors.centerIn: parent
                        text: "Laps appear here"
                        color: root.muted
                        font.pixelSize: 12
                        opacity: 0.6
                    }

                    ListView {
                        id: lapList
                        anchors.fill: parent
                        clip: true
                        spacing: 2
                        interactive: contentHeight > height
                        boundsBehavior: Flickable.StopAtBounds
                        model: root.lapCount

                        delegate: Item {
                            id: lap
                            required property int index
                            readonly property int li: root.lapCount - 1 - index
                            readonly property real total: Services.Chrono.laps[li] ?? 0
                            readonly property real split: total - (li > 0 ? (Services.Chrono.laps[li - 1] ?? 0) : 0)

                            width: lapList.width
                            height: 28

                            Rectangle {
                                anchors.fill: parent
                                radius: 10
                                color: Qt.rgba(1, 1, 1, 0.05)
                            }
                            Text {
                                x: 12
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Lap " + (lap.li + 1)
                                color: root.muted
                                font.pixelSize: 12
                            }
                            Text {
                                x: 76
                                anchors.verticalCenter: parent.verticalCenter
                                text: Services.Chrono.fmtSw(lap.split)
                                color: lap.index === 0 ? root.gold : root.ink
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                text: Services.Chrono.fmtSw(lap.total)
                                color: root.muted
                                font.pixelSize: 12
                            }
                        }
                    }
                }

                // pomodoro: lengths in minutes and automatic transitions
                Item {
                    anchors.fill: parent
                    opacity: root.isPomo ? 1 : 0
                    visible: opacity > 0.01
                    Behavior on opacity { NumberAnimation { duration: 140 } }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 8

                        Unit {
                            width: 56
                            label: "focus min"; value: Services.Chrono.pomoFocusMin; editable: true
                            accent: root.gold; ink: root.ink; muted: root.muted
                            onStep: d => Services.Chrono.pomoSetMinutes("focus", Services.Chrono.pomoFocusMin + d)
                        }
                        Unit {
                            width: 56
                            label: "short min"; value: Services.Chrono.pomoShortMin; editable: true
                            accent: root.gold; ink: root.ink; muted: root.muted
                            onStep: d => Services.Chrono.pomoSetMinutes("short", Services.Chrono.pomoShortMin + d)
                        }
                        Unit {
                            width: 56
                            label: "long min"; value: Services.Chrono.pomoLongMin; editable: true
                            accent: root.gold; ink: root.ink; muted: root.muted
                            onStep: d => Services.Chrono.pomoSetMinutes("long", Services.Chrono.pomoLongMin + d)
                        }
                        AutoCell {
                            label: "auto-start"
                            checked: Services.Chrono.pomoAuto
                            accent: root.gold; muted: root.muted
                            onFlipped: Services.Chrono.pomoSetAuto(!Services.Chrono.pomoAuto)
                        }
                    }
                }
            }
        }

        // ---- controls ----
        Item {
            width: parent.width
            height: 46

            // timer
            Row {
                visible: root.isTimer
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6

                Btn {
                    width: 168; primary: true
                    label: root.primaryLabel
                    usable: root.phase !== "idle" || root.totalSec > 0
                    accent: root.gold; ink: root.ink; textOnGold: root.textOnGold
                    onClicked: Services.Chrono.timerToggle()
                }
                Btn {
                    width: 90
                    label: "Reset"
                    usable: root.phase !== "idle"
                    accent: root.gold; ink: root.ink; textOnGold: root.textOnGold
                    onClicked: Services.Chrono.timerReset()
                }
            }

            // stopwatch
            Row {
                visible: root.isStopwatch
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6

                Btn {
                    width: 108; primary: true
                    label: root.swPhase === "running" ? "Pause" : (root.swPhase === "paused" ? "Resume" : "Start")
                    accent: root.gold; ink: root.ink; textOnGold: root.textOnGold
                    onClicked: Services.Chrono.swToggle()
                }
                Btn {
                    width: 72
                    label: "Lap"
                    usable: root.swPhase === "running"
                    accent: root.gold; ink: root.ink; textOnGold: root.textOnGold
                    onClicked: Services.Chrono.swLap()
                }
                Btn {
                    width: 72
                    label: "Reset"
                    usable: root.swPhase !== "idle"
                    accent: root.gold; ink: root.ink; textOnGold: root.textOnGold
                    onClicked: Services.Chrono.swReset()
                }
            }

            // pomodoro
            Row {
                visible: root.isPomo
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6

                Btn {
                    width: 108; primary: true
                    label: root.pState === "running" ? "Pause" : (root.pState === "paused" ? "Resume" : "Start")
                    accent: root.accentNow; ink: root.ink; textOnGold: root.textOnGold
                    onClicked: Services.Chrono.pomoToggle()
                }
                Btn {
                    width: 72
                    label: "Skip"
                    accent: root.gold; ink: root.ink; textOnGold: root.textOnGold
                    onClicked: Services.Chrono.pomoSkip()
                }
                Btn {
                    width: 72
                    label: "Reset"
                    usable: !root.pFresh
                    accent: root.gold; ink: root.ink; textOnGold: root.textOnGold
                    onClicked: Services.Chrono.pomoReset()
                }
            }
        }
    }
}
