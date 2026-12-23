pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property bool pickerOpen: false
    property var config

    readonly property string current: config ? config.layoutMode : "vertical"
    readonly property var styles: [
        { id: "horizontal", name: "Horizontal", hint: "A calm, full width bar", ready: true },
        { id: "vertical", name: "Vertical", hint: "A compact rail with attached panels", ready: true },
        { id: "dashboard", name: "Dashboard", hint: "An expanding dashboard pill", ready: true }
    ]

    function set(id) {
        for (let i = 0; i < styles.length; i++) {
            if (styles[i].id === id) {
                if (!config) return false
                config.setLayout(id)
                return true
            }
        }
        return false
    }

    function togglePicker() { pickerOpen = !pickerOpen }
}
