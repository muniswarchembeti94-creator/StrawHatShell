pragma Singleton

import QtQuick
import Quickshell

// ZenoShell's styles are persisted through StrawHat's existing Config.qml.
// Its Classic and Vertical previews select the existing StrawHat layouts.
Singleton {
    id: root

    property var config
    property bool pickerOpen: false
    property string dashVariant: "notch"
    readonly property bool dashAttached: dashVariant === "attached" || dashVariant === "notch"
    readonly property bool dashNotch: dashVariant === "notch"
    readonly property var dashVariants: [
        { id: "pill", name: "Pill", hint: "The floating pill" },
        { id: "attached", name: "Attached", hint: "A bar fused with the top edge" },
        { id: "notch", name: "Notch", hint: "Small tab, opens on hover" }
    ]
    property string classicVariant: "bar"
    readonly property bool classicBar: current === "classic" && classicVariant === "bar"
    readonly property bool classicLook: current === "classic" && classicVariant !== "bar"
    readonly property var classicVariants: [
        { id: "bar", name: "Bar", hint: "The original islands" },
        { id: "full", name: "Full", hint: "Band across the screen" },
        { id: "capsules", name: "Capsules", hint: "Separate dark capsules" },
        { id: "floating", name: "Floating", hint: "Small pills and a dock" }
    ]
    readonly property int classicReserve: classicVariant === "capsules" ? 44 : (classicVariant === "floating" ? 48 : 34)
    readonly property bool classicPlain: classicLook && (classicVariant === "full" || classicVariant === "floating")
    property bool variantOpen: false
    property string variantScreen: ""

    readonly property string current: {
        if (!config) return "island"
        if (config.layoutMode === "horizontal") return "classic"
        if (config.layoutMode === "vertical") return "side"
        if (config.layoutMode === "dashboard") return "dash"
        return "island"
    }
    readonly property var styles: [
        { id: "island", name: "Island", hint: "ZenoShell's expanding islands", ready: true },
        { id: "classic", name: "Horizontal", hint: "StrawHat's existing horizontal bar", ready: true },
        { id: "dash", name: "Dashboard", hint: "ZenoShell's expandable dashboard", ready: true },
        { id: "side", name: "Vertical", hint: "StrawHat's existing vertical rail", ready: true }
    ]

    function set(id) {
        if (!config) return false
        const layouts = { island: "island", classic: "horizontal", dash: "dashboard", side: "vertical" }
        if (layouts[id] === undefined) return false
        config.setLayout(layouts[id])
        pickerOpen = false
        return true
    }

    function setDashVariant(id) {
        if (!dashVariants.some(v => v.id === id)) return false
        dashVariant = id
        return true
    }
    function setClassicVariant(id) {
        if (!classicVariants.some(v => v.id === id)) return false
        classicVariant = id
        return true
    }
    function setVariant(id) { return current === "classic" ? setClassicVariant(id) : setDashVariant(id) }
    function openVariants(screenName) { variantScreen = screenName; variantOpen = true }
    function togglePicker() { pickerOpen = !pickerOpen }
}
