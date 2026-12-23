import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services

// The "Notch" version of the Dashboard, mouse over: the Nook.
//   top: wifi + battery · audio bars (cava) · settings
//   below: the song on the left, the week with today's events in the middle, your photo on the right
Item {
    id: root

    property bool active: false          // visible (the island is in "peek")
    signal settingsRequested()

    SystemClock { id: clock; precision: SystemClock.Minutes }

    // Everything follows the theme: the card is Theme.island, the text Theme.foreground
    function fa(a) { return Qt.rgba(Theme.foreground.r, Theme.foreground.g, Theme.foreground.b, a) }
    readonly property color dim: fa(0.10)
    readonly property color hair: fa(0.10)
    readonly property var loc: Qt.locale("en_US")

    // First note of today that has not passed yet
    function two(n) { return (n < 10 ? "0" : "") + n }
    readonly property var nextEvent: {
        const d = clock.date
        const hm = two(d.getHours()) + ":" + two(d.getMinutes())
        const l = Notes.forDate(Notes.keyOf(d))
        for (let i = 0; i < l.length; i++)
            if (!l[i].time || l[i].time >= hm) return l[i]
        return null
    }

    // ---- header: wifi + battery | workspaces (cava bars) | settings ----
    WifiRing {
        x: 24; y: 14
        size: 32
    }

    // Audio bars (cava): they move with the sound, in the middle of the top edge
    Spectrum {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 12
        height: 36
        tone: Theme.accent
    }

    Item {
        anchors.right: parent.right
        anchors.rightMargin: 24
        y: 18
        width: 28; height: 28
        Glyph {
            anchors.centerIn: parent
            kind: "gear"; size: 20
            color: gm.containsMouse ? Theme.foreground : Theme.muted
        }
        MouseArea { id: gm; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.settingsRequested() }
    }

    // ================= Nook =================
    Item {
        id: nook
        anchors.left: parent.left; anchors.right: parent.right
        y: 62
        height: parent.height - 62 - 18

        // ---- music ----
        Item {
            id: music
            x: 24
            width: 290
            height: parent.height

            ClippingRectangle {
                id: cover
                width: 100; height: 100
                anchors.verticalCenter: parent.verticalCenter
                radius: 20
                color: root.fa(0.08)
                Image {
                    anchors.fill: parent
                    visible: Media.active && Media.artUrl !== ""
                    source: Media.artUrl
                    fillMode: Image.PreserveAspectCrop
                    sourceSize: Qt.size(220, 220)
                    asynchronous: true
                }
                Glyph {
                    visible: !(Media.active && Media.artUrl !== "")
                    anchors.centerIn: parent
                    kind: "play"; size: 30; color: Theme.muted
                }
            }

            Column {
                x: cover.width + 18
                width: parent.width - x
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Text {
                    width: parent.width
                    text: Media.active ? (Media.title || "Unknown") : "Nothing playing"
                    elide: Text.ElideRight
                    color: Theme.foreground
                    font.family: Theme.fontFamily; font.pixelSize: 17; font.bold: true
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: Media.active ? Media.album : ""
                    elide: Text.ElideRight
                    color: root.fa(0.75)
                    font.family: Theme.fontFamily; font.pixelSize: 14; font.bold: true
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: Media.active ? Media.artist : "Play something and it shows up here"
                    elide: Text.ElideRight
                    color: Theme.muted
                    font.family: Theme.fontFamily; font.pixelSize: 13
                }
                Row {
                    visible: Media.active
                    topPadding: 8
                    spacing: 12
                    MediaButton { kind: "prev"; enabled: Media.canPrevious; onClicked: Media.previous() }
                    MediaButton { kind: Media.playing ? "pause" : "play"; enabled: Media.canToggle; onClicked: Media.toggle() }
                    MediaButton { kind: "next"; enabled: Media.canNext; onClicked: Media.next() }
                }
            }
        }

        Rectangle { x: 24 + 290 + 18; width: 1; height: parent.height - 8; anchors.verticalCenter: parent.verticalCenter; color: root.hair }

        // ---- week and events ----
        Item {
            id: week
            x: 24 + 290 + 36
            width: 340
            height: parent.height

            Row {
                id: weekRow
                anchors.horizontalCenter: parent.horizontalCenter
                y: 4
                spacing: 14

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.loc.toString(clock.date, "MMM")
                    color: Theme.foreground
                    font.family: Theme.fontFamily; font.pixelSize: 28; font.bold: true
                }

                Row {
                    spacing: 6
                    Repeater {
                        model: 6
                        delegate: Item {
                            id: cell
                            required property int index
                            // today is the second one; one day before, then the following days
                            readonly property var d: new Date(clock.date.getFullYear(), clock.date.getMonth(), clock.date.getDate() + index - 1)
                            readonly property bool isToday: index === 1
                            readonly property bool weekend: d.getDay() === 0 || d.getDay() === 6
                            readonly property int notes: Notes.count(Notes.keyOf(d))
                            width: 34; height: 52
                            Column {
                                anchors.horizontalCenter: parent.horizontalCenter
                                spacing: 4
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: cell.isToday ? root.loc.dayName(cell.d.getDay(), Locale.ShortFormat).toUpperCase()
                                                       : root.loc.dayName(cell.d.getDay(), Locale.NarrowFormat).toUpperCase()
                                    color: cell.isToday ? Theme.muted : (cell.weekend ? Theme.danger : Theme.muted)
                                    opacity: cell.isToday ? 1 : 0.8
                                    font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: root.two(cell.d.getDate())
                                    color: cell.isToday ? Theme.accent : (cell.notes > 0 ? Theme.note : (cell.weekend ? Theme.danger : Theme.muted))
                                    font.family: Theme.fontFamily
                                    font.pixelSize: cell.isToday ? 24 : 17
                                    font.bold: cell.isToday || cell.notes > 0
                                }
                            }
                        }
                    }
                }
            }

            // today's event
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: weekRow.bottom
                anchors.topMargin: 14
                spacing: 6
                Glyph {
                    anchors.horizontalCenter: parent.horizontalCenter
                    kind: "star"; size: 16; color: root.nextEvent ? Theme.note : Theme.muted
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.min(implicitWidth, week.width - 20)
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                    text: root.nextEvent ? ((root.nextEvent.time ? root.nextEvent.time + "  " : "") + root.nextEvent.title) : "Nothing for today"
                    color: root.nextEvent ? Theme.foreground : Theme.muted
                    font.family: Theme.fontFamily; font.pixelSize: 15
                }
            }
        }

        Rectangle { x: week.x + week.width + 8; width: 1; height: parent.height - 8; anchors.verticalCenter: parent.verticalCenter; color: root.hair }

        // ---- profile photo ----
        Item {
            id: photo
            anchors.right: parent.right
            anchors.rightMargin: 24
            width: 118; height: 118
            anchors.verticalCenter: parent.verticalCenter

            ClippingRectangle {
                anchors.fill: parent
                radius: width * Profile.photoRadius
                color: root.fa(0.08)
                Image {
                    anchors.fill: parent
                    visible: Profile.photoUrl !== ""
                    source: Profile.photoUrl
                    fillMode: Image.PreserveAspectCrop
                    sourceSize: Qt.size(240, 240)
                    asynchronous: true
                }
                Text {
                    visible: Profile.photoUrl === ""
                    anchors.centerIn: parent
                    text: Profile.shownName.charAt(0).toUpperCase()
                    color: Theme.accent
                    font.family: Theme.fontFamily; font.pixelSize: 44; font.bold: true
                }
            }

            // lock the screen
            Rectangle {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.rightMargin: -4; anchors.bottomMargin: -4
                width: 28; height: 28; radius: 14
                color: lk.containsMouse ? root.fa(0.22) : root.fa(0.12)
                Glyph { anchors.centerIn: parent; kind: "lock"; size: 14; color: Theme.foreground }
                MouseArea { id: lk; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Power.run("lock") }
            }
        }
    }
}
