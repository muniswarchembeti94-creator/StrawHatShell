// StrawHat vertical shell (stage 3)
import QtQuick

// Clipboard history (cliphist). Its own panel, separate from the status panels:
// search, click an entry to copy it, hover to delete. Enter copies the first match,
// Escape closes. Stays open while you use it.
Item {
    id: root

    implicitWidth: 280
    implicitHeight: col.implicitHeight

    readonly property bool sticky: false
    readonly property bool wantsKeyboard: true
    signal closeRequested()

    property string query: ""
    property bool confirmWipe: false

    readonly property var filtered: {
        const q = root.query.trim().toLowerCase();
        const all = ClipState.items;
        if (q === "") return all;
        return all.filter(it => it.image ? "image".indexOf(q) >= 0 : it.text.toLowerCase().indexOf(q) >= 0);
    }

    function copyItem(it) {
        ClipState.copy(it.raw);
        root.closeRequested();
    }

    Component.onCompleted: {
        ClipState.refresh();
        Qt.callLater(search.forceActiveFocus);
    }

    Timer { id: wipeReset; interval: 3000; onTriggered: root.confirmWipe = false }

    Column {
        id: col
        width: parent.width
        spacing: 10

        PHeader {
            width: parent.width
            title: "Clipboard"
            subtitle: ClipState.available ? ClipState.items.length + " saved" : ""

            Rectangle {
                visible: ClipState.available && ClipState.items.length > 0
                width: wipeText.implicitWidth + 18; height: 26; radius: 9
                anchors.verticalCenter: parent.verticalCenter
                color: root.confirmWipe ? Theme.red : (wipeArea.containsMouse ? Theme.surfaceHigh : Theme.surface)
                Text { id: wipeText; anchors.centerIn: parent; text: root.confirmWipe ? "Sure?" : "Clear"; color: Theme.text; font.pixelSize: 11 }
                MouseArea {
                    id: wipeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.confirmWipe) { ClipState.wipe(); root.confirmWipe = false; }
                        else { root.confirmWipe = true; wipeReset.restart(); }
                    }
                }
            }
            Rectangle {
                width: 26; height: 26; radius: 9
                anchors.verticalCenter: parent.verticalCenter
                color: closeArea.containsMouse ? Theme.surfaceHigh : Theme.surface
                Text { anchors.centerIn: parent; text: "\u2715"; color: Theme.textSecondary; font.pixelSize: 11 }
                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested()
                }
            }
        }

        Rectangle {
            visible: ClipState.available
            width: parent.width
            height: 36
            radius: 12
            color: Theme.surface
            border.width: search.activeFocus ? 1 : 0
            border.color: Theme.gold

            TextInput {
                id: search
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.text
                font.pixelSize: 13
                clip: true
                onTextChanged: root.query = text
                onAccepted: if (root.filtered.length > 0) root.copyItem(root.filtered[0])
                Keys.onEscapePressed: root.closeRequested()
            }
            Text {
                visible: search.text === "" && !search.activeFocus
                anchors.verticalCenter: parent.verticalCenter
                x: 12
                text: "Search clipboard"
                color: Theme.textSecondary
                font.pixelSize: 13
            }
        }

        ListView {
            id: list
            visible: ClipState.available
            width: parent.width
            height: Math.min(contentHeight, 300)
            clip: true
            spacing: 2
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            model: root.filtered

            delegate: PItem {
                id: row
                required property var modelData
                width: list.width
                height: 38
                onClicked: root.copyItem(row.modelData)

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 26
                    elide: Text.ElideRight
                    text: row.modelData.image ? "Image  " + row.modelData.size : row.modelData.text
                    color: row.modelData.image ? Theme.textSecondary : Theme.text
                    font.pixelSize: 13
                }
                Rectangle {
                    visible: row.hovered
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    width: 22; height: 22; radius: 8
                    color: delArea.containsMouse ? Theme.red : Theme.surfaceHighest
                    Text { anchors.centerIn: parent; text: "\u2715"; color: Theme.text; font.pixelSize: 10 }
                    MouseArea {
                        id: delArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ClipState.remove(row.modelData.raw)
                    }
                }
            }
        }

        Text {
            visible: ClipState.available && ClipState.loaded && root.filtered.length === 0
            width: parent.width
            text: root.query !== "" ? "No matches." : "Nothing copied yet."
            color: Theme.textSecondary
            font.pixelSize: 13
        }

        Text {
            visible: !ClipState.available
            width: parent.width
            wrapMode: Text.WordWrap
            color: Theme.textSecondary
            font.pixelSize: 12
            text: "Clipboard history needs cliphist and wl-clipboard:\n  sudo dnf install cliphist wl-clipboard"
        }
    }
}
