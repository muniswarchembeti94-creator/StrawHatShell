import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.services as Services

// PC/System Components popout. SysStats is sampled in detailed mode only while
// this view is loaded, so its values stay live without duplicating collectors.
Item {
    id: root

    property string fedoraVersion: "Unavailable"
    implicitWidth: 320
    implicitHeight: content.implicitHeight

    function gb(bytes) {
        return (bytes / 1073741824).toFixed(1) + " GB"
    }

    function uptimeText(seconds) {
        const days = Math.floor(seconds / 86400)
        const hours = Math.floor((seconds % 86400) / 3600)
        const minutes = Math.floor((seconds % 3600) / 60)
        return (days > 0 ? days + "d " : "") + (hours > 0 || days > 0 ? hours + "h " : "") + minutes + "m"
    }

    function readFedoraVersion() {
        const match = osRelease.text().match(/^PRETTY_NAME="?([^"\n]*)"?/m)
        root.fedoraVersion = match ? match[1] : "Unavailable"
    }

    Component.onCompleted: {
        Services.SysStats.detailUsers = Services.SysStats.detailUsers + 1
        root.readFedoraVersion()
    }
    Component.onDestruction: Services.SysStats.detailUsers = Math.max(0, Services.SysStats.detailUsers - 1)

    FileView {
        id: osRelease
        path: "/etc/os-release"
        blockLoading: true
        printErrors: false
    }

    Column {
        id: content
        width: parent.width
        spacing: 12

        PHeader { width: parent.width; title: "System Components"; subtitle: "Live system status" }

        GridLayout {
            width: parent.width
            columns: 2
            columnSpacing: 14
            rowSpacing: 7

            Repeater {
                model: [
                    { label: "CPU", value: Services.SysStats.cpuReady ? Math.round(Services.SysStats.cpu * 100) + "%" : "Reading…" },
                    { label: "RAM", value: Services.SysStats.ramReady ? root.gb(Services.SysStats.ramUsed) + " / " + root.gb(Services.SysStats.ramTotal) : "Reading…" },
                    { label: "GPU", value: !Services.SysStats.gpuReady ? "Reading…"
                        : (!Services.SysStats.gpuPresent ? "Not detected"
                            : (Services.SysStats.gpus.some(g => g.busyKnown)
                                ? (Services.SysStats.gpuBusyEstimated ? "~" : "")
                                    + Math.round(Services.SysStats.gpuBusy * 100) + "% · " + Services.SysStats.gpuVendor
                                : "Usage unavailable · " + Services.SysStats.gpuVendor)) },
                    { label: "DISK /", value: Services.SysStats.diskReady
                        ? root.gb(Services.SysStats.diskUsed) + " / " + root.gb(Services.SysStats.diskTotal) + " · " + Math.round(Services.SysStats.disk * 100) + "%"
                        : "Reading…" },
                    { label: "NETWORK", value: !Services.SysStats.networkAvailable ? "Unavailable"
                        : (Services.SysStats.networkReady
                            ? "↓ " + Services.SysStats.fmtRate(Services.SysStats.netDown) + "  ↑ " + Services.SysStats.fmtRate(Services.SysStats.netUp)
                            : "Sampling…") },
                    { label: "BATTERY", value: Services.Battery.present
                        ? Math.round(Services.Battery.percent * 100) + "% · " + Services.Battery.statusText
                        : "Unavailable" },
                    { label: "UPTIME", value: Services.SysStats.uptimeReady ? root.uptimeText(Services.SysStats.uptime) : "Reading…" },
                    { label: "FEDORA", value: root.fedoraVersion },
                    { label: "COMPOSITOR", value: Services.Compositor.kind },
                    { label: "CPU TEMP", value: Services.SysStats.maxTemp > 0 ? Math.round(Services.SysStats.maxTemp) + "°C" : "Unavailable" }
                ]

                delegate: Item {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 39

                    Text {
                        anchors.top: parent.top
                        width: parent.width
                        text: parent.modelData.label
                        color: Theme.textSecondary
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 0.7
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        text: parent.modelData.value
                        color: Theme.text
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Theme.outline
                        opacity: 0.22
                    }
                }
            }
        }
    }
}
