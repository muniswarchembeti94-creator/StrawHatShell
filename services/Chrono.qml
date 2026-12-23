pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    // ---------- Timer (countdown) ----------
    property int timerTotal: 300              // configured duration (seconds)
    property real timerEnd: 0                 // end instant (ms) while running
    property real timerLeftMs: 300000         // ms left when stopped or paused
    property bool timerRunning: false
    property bool timerDone: false

    // ---------- Cronometro ----------
    property real swStart: 0
    property real swElapsedMs: 0
    property bool swRunning: false
    property var laps: []                     // total times at each lap (ms)

    property real now: Date.now()

    readonly property real timerRemainingMs: timerRunning ? Math.max(0, timerEnd - now) : timerLeftMs
    readonly property real swMs: swRunning ? swElapsedMs + (now - swStart) : swElapsedMs

    function pad(n) { return (n < 10 ? "0" : "") + n }

    function fmtTimer(ms) {
        const s = Math.ceil(ms / 1000)
        const h = Math.floor(s / 3600)
        const m = Math.floor((s % 3600) / 60)
        const ss = s % 60
        return (h > 0 ? h + ":" + pad(m) : pad(m)) + ":" + pad(ss)
    }

    function fmtSw(ms) {
        const t = Math.floor(ms / 100)
        return pad(Math.floor(t / 600)) + ":" + pad(Math.floor(t / 10) % 60) + "." + (t % 10)
    }

    readonly property string timerText: fmtTimer(timerRemainingMs)
    readonly property string swText: fmtSw(swMs)

    readonly property string lapsText: {
        if (laps.length === 0) return "No laps"
        let s = ""
        const n = Math.min(2, laps.length)
        for (let i = 0; i < n; i++) {
            const idx = laps.length - 1 - i
            const lapMs = laps[idx] - (idx > 0 ? laps[idx - 1] : 0)
            s += (i > 0 ? "\n" : "") + "Lap " + (idx + 1) + " · " + fmtSw(lapMs)
                 + "   (total " + fmtSw(laps[idx]) + ")"
        }
        return s
    }

    // ---------- Timer ----------
    function quick(sec) {
        now = Date.now()
        timerTotal = sec
        timerLeftMs = sec * 1000
        timerDone = false
        timerEnd = now + timerLeftMs
        timerRunning = true
    }

    function addTime(sec) {
        now = Date.now()
        timerDone = false
        if (timerRunning) {
            timerEnd = Math.max(now, timerEnd + sec * 1000)
        } else {
            timerLeftMs = Math.max(0, timerLeftMs + sec * 1000)
            timerTotal = Math.round(timerLeftMs / 1000)
        }
    }

    function timerToggle() {
        now = Date.now()
        if (timerRunning) {
            timerLeftMs = Math.max(0, timerEnd - now)
            timerRunning = false
        } else {
            if (timerLeftMs <= 0) timerLeftMs = timerTotal * 1000
            if (timerLeftMs <= 0) return
            timerDone = false
            timerEnd = now + timerLeftMs
            timerRunning = true
        }
    }

    function timerReset() {
        timerRunning = false
        timerDone = false
        timerLeftMs = timerTotal * 1000
    }

    function finish() {
        timerRunning = false
        timerLeftMs = 0
        timerDone = true
        Notes.send("Timer finished", fmtTimer(timerTotal * 1000) + " elapsed", "critical")
        Quickshell.execDetached(["sh", Quickshell.shellPath("scripts/alarm.sh")])
    }

    // ---------- Cronometro ----------
    function swToggle() {
        now = Date.now()
        if (swRunning) {
            swElapsedMs += now - swStart
            swRunning = false
        } else {
            swStart = now
            swRunning = true
        }
    }

    function swLap() {
        if (!swRunning) return
        laps = laps.concat([swMs])
    }

    function swReset() {
        swRunning = false
        swElapsedMs = 0
        laps = []
    }

    // ---------- Pomodoro ----------
    // Uses the same single 100 ms tick as the timer and the stopwatch (the Timer at the bottom of
    // this file) and keeps its own state, so the three modes never interfere with each other.
    // TimerPanel only reads these properties and calls these functions; it holds no pomodoro
    // state of its own, so a phase keeps running (and notifies) while the panel is closed.
    //
    //   idle     not running, phase loaded at its full length
    //   running  counting down to pomoEnd, an absolute instant, so it cannot drift
    //   paused   not running, part of the phase already used
    //
    // When a focus phase ends the session counter goes up and the next phase is loaded: a short
    // break, or a long break once pomoCycle sessions are done. It starts by itself only when
    // pomoAuto is on; otherwise it waits for Start.
    readonly property int pomoCycle: 4          // focus sessions before a long break
    property string pomoPhase: "focus"          // focus | short | long
    property int pomoFocusMin: 25
    property int pomoShortMin: 5
    property int pomoLongMin: 15
    property bool pomoAuto: false               // start the next phase by itself
    property int pomoSessions: 0                // completed focus sessions in this cycle (0..pomoCycle)
    property string pomoLastDone: ""            // phase that just ended, until the next one starts
    property int pomoTotal: 25 * 60             // length of the loaded phase (seconds)
    property real pomoEnd: 0                    // end instant (ms) while running
    property real pomoLeftMs: 25 * 60000        // ms left when not running
    property bool pomoRunning: false

    function pomoNext() {
        if (pomoPhase !== "focus") return "focus"
        return pomoSessions >= pomoCycle ? "long" : "short"
    }

    function pomoMinutes(phase) {
        return phase === "long" ? pomoLongMin : (phase === "short" ? pomoShortMin : pomoFocusMin)
    }

    readonly property string pomoNextPhase: pomoNext()
    readonly property real pomoRemainingMs: pomoRunning ? Math.max(0, pomoEnd - now) : pomoLeftMs
    readonly property bool pomoPaused: !pomoRunning && pomoLeftMs > 0 && pomoLeftMs < pomoTotal * 1000
    readonly property string pomoText: fmtTimer(pomoRemainingMs)

    // loads a phase at its full length, stopped
    function pomoLoad(phase) {
        pomoPhase = phase
        pomoTotal = pomoMinutes(phase) * 60
        pomoLeftMs = pomoTotal * 1000
    }

    function pomoToggle() {
        now = Date.now()
        if (pomoRunning) {
            pomoLeftMs = Math.max(0, pomoEnd - now)
            pomoRunning = false
        } else {
            if (pomoLeftMs <= 0) pomoLeftMs = pomoTotal * 1000
            pomoLastDone = ""
            pomoEnd = now + pomoLeftMs
            pomoRunning = true
        }
    }

    // The phase ran out (called by the tick). Only one phase is ever advanced per call: after a
    // suspend the missed time is not replayed phase by phase; an automatic next phase starts
    // from the moment the shell noticed.
    function pomoFinish() {
        pomoRunning = false
        const done = pomoPhase
        if (done === "focus") pomoSessions = Math.min(pomoCycle, pomoSessions + 1)
        else if (done === "long") pomoSessions = 0
        const next = pomoNext()
        pomoLoad(next)
        pomoLastDone = done

        if (done === "focus")
            Notes.send("Focus complete \u00B7 " + pomoSessions + "/" + pomoCycle,
                       next === "long" ? "Time for a " + pomoLongMin + " min long break"
                                       : "Take a " + pomoShortMin + " min break", "normal")
        else
            Notes.send("Break over", "Ready for the next focus session (" + pomoFocusMin + " min)", "normal")

        if (pomoAuto) pomoToggle()
    }

    // Moves to the next phase without crediting a focus session. Keeps running if it was running.
    function pomoSkip() {
        const wasRunning = pomoRunning
        if (pomoPhase === "long") pomoSessions = 0
        pomoRunning = false
        pomoLoad(pomoNext())
        pomoLastDone = ""
        if (wasRunning) pomoToggle()
    }

    // Back to the start of the cycle: focus, 0 sessions, full length, stopped.
    function pomoReset() {
        pomoRunning = false
        pomoSessions = 0
        pomoLastDone = ""
        pomoLoad("focus")
    }

    // A phase that has not started follows a new length at once; a running or paused one keeps
    // its own length and the new value applies from the next phase.
    function pomoApplyConfig() {
        if (!pomoRunning && pomoLeftMs === pomoTotal * 1000) pomoLoad(pomoPhase)
    }

    function pomoSetMinutes(which, min) {
        const v = Math.max(1, Math.min(which === "focus" ? 180 : 60, Math.round(min)))
        if (which === "focus") pomoFocusMin = v
        else if (which === "short") pomoShortMin = v
        else pomoLongMin = v
        pomoApplyConfig()
        pomoSaveTimer.restart()
    }

    function pomoSetAuto(on) {
        pomoAuto = on
        pomoSaveTimer.restart()
    }

    // ---- settings file (lengths and automatic transitions; the running state is not saved) ----
    readonly property string pomoPath: Quickshell.env("HOME") + "/.local/state/quickshell/pomodoro.json"

    FileView {
        id: pomoStore
        path: root.pomoPath
        blockLoading: true
        printErrors: false
    }

    function pomoLoadConfig() {
        try {
            const d = JSON.parse(pomoStore.text())
            const lim = (v, hi, def) => Number.isFinite(v) ? Math.max(1, Math.min(hi, Math.round(v))) : def
            pomoFocusMin = lim(d.focus, 180, 25)
            pomoShortMin = lim(d.short, 60, 5)
            pomoLongMin = lim(d.long, 60, 15)
            pomoAuto = d.auto === true
            pomoApplyConfig()
        } catch (e) {}
    }

    function pomoSaveConfig() {
        Quickshell.execDetached(["sh", "-c",
            "mkdir -p \"$(dirname \"$2\")\" && printf '%s' \"$1\" > \"$2.tmp\" && mv \"$2.tmp\" \"$2\"",
            "sh",
            JSON.stringify({ version: 1, focus: pomoFocusMin, short: pomoShortMin, long: pomoLongMin, auto: pomoAuto }),
            pomoPath])
    }

    // 600 ms debounce so holding a stepper writes the file once. It counts nothing.
    Timer {
        id: pomoSaveTimer
        interval: 600
        onTriggered: root.pomoSaveConfig()
    }

    Component.onCompleted: pomoLoadConfig()

    Timer {
        interval: 100
        running: root.timerRunning || root.swRunning || root.pomoRunning
        repeat: true
        onTriggered: {
            root.now = Date.now()
            if (root.timerRunning && root.now >= root.timerEnd) root.finish()
            if (root.pomoRunning && root.now >= root.pomoEnd) root.pomoFinish()
        }
    }
}
