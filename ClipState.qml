pragma Singleton
import QtQuick
import Quickshell
import qs.services as Zeno

// StrawHat's clipboard panel and ZenoShell's dashboard/launcher share the
// same cliphist watcher and thumbnail cache, with the older row shape exposed
// here for the existing ClipboardPanel.qml.
Singleton {
    id: root

    property bool loaded: false
    readonly property bool available: Zeno.ClipHist.available
    readonly property bool watching: Zeno.ClipHist.available
    readonly property bool watchChecked: true
    readonly property var items: Zeno.ClipHist.items.map(item => ({
        raw: item.raw,
        id: item.id,
        text: item.isImage ? ("Image " + item.w + "×" + item.h) : item.preview,
        image: item.isImage,
        size: item.isImage ? (item.w + "×" + item.h) : ""
    }))

    function refresh() { Zeno.ClipHist.refresh(); loaded = true }
    function copy(raw) { Zeno.ClipHist.paste(String(raw).split("\t")[0]) }
    function remove(raw) { Zeno.ClipHist.remove(raw) }
    function wipe() { Zeno.ClipHist.wipe(); loaded = true }

    Connections {
        target: Zeno.ClipHist
        function onItemsChanged() { root.loaded = true }
        function onAvailableChanged() { if (Zeno.ClipHist.available) root.refresh() }
    }
}
