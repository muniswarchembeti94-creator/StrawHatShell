// StrawHat vertical shell (stage 3)
import QtQuick
import Quickshell.Services.Pipewire

// Output volume and device, microphone volume.
Item {
    id: root

    readonly property bool sticky: true

    implicitWidth: 280
    implicitHeight: col.implicitHeight

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }

    readonly property var sinks: (Pipewire.nodes?.values ?? []).filter(n => n.isSink && !n.isStream && n.audio)

    function label(n) { return n.description || n.nickname || n.name || "Unknown"; }

    Column {
        id: col
        width: parent.width
        spacing: 12

        PHeader {
            width: parent.width
            title: "Sound"
            subtitle: root.sink ? root.label(root.sink) : "No output device"
            Text {
                text: (root.sink?.audio?.muted ?? false) ? "Muted" : Math.round((root.sink?.audio?.volume ?? 0) * 100) + "%"
                color: Theme.gold
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
        }

        Row {
            width: parent.width
            spacing: 8

            Item {
                id: muteBtn
                width: 34
                height: 34
                anchors.verticalCenter: parent.verticalCenter
                Rectangle {
                    anchors.fill: parent
                    radius: 12
                    color: (root.sink?.audio?.muted ?? false) ? Theme.gold : (mm.containsMouse ? Theme.surfaceHigh : Theme.surface)
                }
                VolumeIcon {
                    anchors.centerIn: parent
                    volume: root.sink?.audio?.volume ?? 0
                    muted: root.sink?.audio?.muted ?? false
                }
                MouseArea {
                    id: mm
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.sink?.audio) root.sink.audio.muted = !root.sink.audio.muted
                }
            }

            PSlider {
                width: parent.width - muteBtn.width - 8
                anchors.verticalCenter: parent.verticalCenter
                value: root.sink?.audio?.volume ?? 0
                dimmed: root.sink?.audio?.muted ?? false
                onMoved: v => { if (root.sink?.audio) root.sink.audio.volume = v; }
            }
        }

        // output devices
        Column {
            visible: root.sinks.length > 1
            width: parent.width
            spacing: 2

            Text { text: "Output"; color: Theme.textSecondary; font.pixelSize: 12; bottomPadding: 4 }

            Repeater {
                model: root.sinks

                PItem {
                    id: dev
                    required property var modelData
                    width: col.width
                    height: 38
                    selected: Pipewire.defaultAudioSink && dev.modelData.id === Pipewire.defaultAudioSink.id
                    onClicked: Pipewire.preferredDefaultAudioSink = dev.modelData

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        elide: Text.ElideRight
                        text: root.label(dev.modelData)
                        color: Theme.text
                        font.pixelSize: 13
                    }
                }
            }
        }

        // microphone
        Column {
            visible: root.source !== null && root.source !== undefined
            width: parent.width
            spacing: 4

            Item {
                width: parent.width
                height: 18
                Text { text: "Microphone"; color: Theme.textSecondary; font.pixelSize: 12 }
                Text {
                    anchors.right: parent.right
                    text: (root.source?.audio?.muted ?? false) ? "Muted" : Math.round((root.source?.audio?.volume ?? 0) * 100) + "%"
                    color: Theme.textSecondary
                    font.pixelSize: 12
                }
            }
            PSlider {
                width: parent.width
                value: root.source?.audio?.volume ?? 0
                dimmed: root.source?.audio?.muted ?? false
                onMoved: v => { if (root.source?.audio) root.source.audio.volume = v; }
            }
        }
    }
}
