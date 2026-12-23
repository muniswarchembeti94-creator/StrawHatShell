pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// ZenoShell color recipes over StrawHat's live Matugen palette. This service
// never changes the wallpaper palette or writes pywal state.
// Saved in ~/.local/state/quickshell/appearance.json
Singleton {
    id: root

    readonly property string stateDir: Quickshell.env("HOME") + "/.local/state/quickshell"

    property string mode: "auto"
    property string theme: "classic"
    property bool pickerOpen: false      // the selector inside the pill / side panel
    property string pickerScreen: ""    // monitor where it opens ("" = all)
    property bool applying: false

    readonly property var themes: [
        { id: "classic",    name: "Classic",       hint: "As it always was" },
        { id: "vivid",      name: "Vivid",         hint: "The most saturated color" },
        { id: "complement", name: "Complementary", hint: "Opposite hue to the wallpaper" },
        { id: "triad",      name: "Triad",         hint: "Three balanced hues" },
        { id: "analog",     name: "Analogous",     hint: "Neighbouring hues, soft" },
        { id: "mono",       name: "Monochrome",    hint: "One single hue" },
        { id: "tinted",     name: "Tinted",        hint: "Surfaces take the accent" },
        { id: "sober",      name: "Sober",         hint: "Muted and neutral" },
        { id: "contrast",   name: "Contrast",      hint: "Pure black / white, sharp" },
        { id: "neon",       name: "Neon",          hint: "Saturation to the max" }
    ]

    FileView {
        id: store
        path: root.stateDir + "/appearance.json"
        blockLoading: true
        printErrors: false
    }

    function save() {
        try { store.setText(JSON.stringify({ mode: mode, theme: theme })) } catch (e) { console.log("appearance: save:", e) }
    }

    function setTheme(id) {
        for (let i = 0; i < themes.length; i++) {
            if (themes[i].id === id) { theme = id; save(); return true }
        }
        return false
    }

    function setMode(m) {
        if (m === "toggle") m = (mode === "light") ? "dark" : "light"
        if (m !== "light" && m !== "dark" && m !== "auto") return false
        mode = m
        save()
        applying = false
        return true
    }

    function open(screenName) {
        pickerScreen = screenName
        pickerOpen = true
    }

    function togglePicker() { pickerOpen = !pickerOpen }

    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", stateDir])
        try {
            const d = JSON.parse(store.text())
            if (d.mode === "light" || d.mode === "dark" || d.mode === "auto") mode = d.mode
            for (let i = 0; i < themes.length; i++) if (themes[i].id === d.theme) theme = d.theme
        } catch (e) {}
    }
}
