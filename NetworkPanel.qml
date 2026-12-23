// StrawHat vertical shell (stage 3)
import QtQuick
import Quickshell
import Quickshell.Io

// Wi-Fi through nmcli (NetworkManager). Lists networks, connects (asking for a password
// when a new secured network needs one), disconnects, toggles the radio. Nothing runs
// while the panel is closed.
Item {
    id: root

    implicitWidth: 280
    implicitHeight: col.implicitHeight

    // while a password is being typed the panel stays open and takes the keyboard
    readonly property bool sticky: askFor !== ""
    readonly property bool wantsKeyboard: askFor !== ""
    signal closeRequested()

    property bool wifiOn: true
    property var nets: []
    property string wifiDev: ""
    property bool wired: false
    property bool loaded: false
    property string askFor: ""        // network waiting for a password
    property string busy: ""          // network being connected
    property string error: ""
    readonly property var current: nets.find(n => n.inUse) ?? null

    // ---- parsing (pure, so it can be tested on its own) ----
    function splitTerse(line) {
        const out = [];
        let cur = "";
        for (let i = 0; i < line.length; i++) {
            const c = line[i];
            if (c === "\\" && i + 1 < line.length) { cur += line[i + 1]; i++; }
            else if (c === ":") { out.push(cur); cur = ""; }
            else cur += c;
        }
        out.push(cur);
        return out;
    }

    function parse(text) {
        const parts = text.split(/@@(NETS|KNOWN|DEV)@@\n?/);
        const sec = {};
        for (let i = 1; i + 1 < parts.length; i += 2) sec[parts[i]] = parts[i + 1];
        const lines = s => (s || "").split("\n").filter(l => l.trim() !== "");

        const known = new Set();
        for (const l of lines(sec.KNOWN)) {
            const f = splitTerse(l);
            if (f.length >= 2 && f[1].indexOf("wireless") >= 0) known.add(f[0]);
        }

        const best = {};
        for (const l of lines(sec.NETS)) {
            const f = splitTerse(l);
            if (f.length < 4 || f[2] === "") continue;
            const ssid = f[2];
            const signal = parseInt(f[1]) || 0;
            const prev = best[ssid];
            const entry = {
                ssid: ssid,
                signal: signal,
                secured: f[3] !== "" && f[3] !== "--",
                inUse: f[0] === "*",
                known: known.has(ssid)
            };
            if (!prev) best[ssid] = entry;
            else {
                entry.inUse = entry.inUse || prev.inUse;
                if (prev.signal > entry.signal) { entry.signal = prev.signal; }
                best[ssid] = entry;
            }
        }
        const nets = Object.values(best).sort((a, b) =>
            (b.inUse - a.inUse) || (b.known - a.known) || (b.signal - a.signal));

        let wifiDev = "", wired = false;
        for (const l of lines(sec.DEV)) {
            const f = splitTerse(l);
            if (f.length < 3) continue;
            if (f[1] === "wifi" && wifiDev === "") wifiDev = f[0];
            if (f[1] === "ethernet" && f[2] === "connected") wired = true;
        }
        return { wifiOn: (parts[0] || "").trim() === "enabled", nets: nets, wifiDev: wifiDev, wired: wired };
    }

    function refresh() { if (!listProc.running) listProc.running = true; }

    function connectTo(n, password) {
        root.error = "";
        root.busy = n.ssid;
        if (n.known && password === "")
            connProc.command = ["nmcli", "connection", "up", "id", n.ssid];
        else if (password !== "")
            connProc.command = ["nmcli", "device", "wifi", "connect", n.ssid, "password", password];
        else
            connProc.command = ["nmcli", "device", "wifi", "connect", n.ssid];
        connProc.target = n;
        connProc.running = true;
    }

    function pick(n) {
        if (n.inUse || root.busy !== "") return;
        root.error = "";
        if (n.secured && !n.known) { root.askFor = n.ssid; return; }
        root.connectTo(n, "");
    }

    Component.onCompleted: {
        refresh();
        rescan.running = true;
        later.restart();
    }

    Timer { id: later; interval: 2500; onTriggered: root.refresh() }

    Process {
        id: listProc
        command: ["sh", "-c",
            "nmcli radio wifi; echo @@NETS@@; nmcli -t -f IN-USE,SIGNAL,SSID,SECURITY device wifi list --rescan no; " +
            "echo @@KNOWN@@; nmcli -t -f NAME,TYPE connection show; echo @@DEV@@; nmcli -t -f DEVICE,TYPE,STATE device"]
        stdout: StdioCollector {
            id: listOut
            onStreamFinished: {
                const r = root.parse(listOut.text);
                root.wifiOn = r.wifiOn;
                root.nets = r.nets;
                root.wifiDev = r.wifiDev;
                root.wired = r.wired;
                root.loaded = true;
            }
        }
    }

    Process { id: rescan; command: ["nmcli", "device", "wifi", "rescan"] }

    Process {
        id: connProc
        property var target: null
        stderr: StdioCollector { id: connErr }
        onExited: (code, status) => {
            const n = connProc.target;
            root.busy = "";
            if (code === 0) {
                root.askFor = "";
                root.error = "";
            } else {
                const msg = connErr.text.trim().split("\n")[0];
                if (n && /secrets|password|802-1x/i.test(msg)) root.askFor = n.ssid;
                else root.error = msg !== "" ? msg.replace(/^Error:\s*/, "") : "Could not connect";
            }
            root.refresh();
        }
    }

    Process {
        id: actProc
        onExited: (code, status) => later.restart()
    }

    function run(cmd) { actProc.command = cmd; actProc.running = true; }

    // ---- UI ----
    component Bars: Row {
        property int signal: 0
        readonly property int level: signal >= 67 ? 3 : (signal >= 34 ? 2 : 1)
        spacing: 2
        Repeater {
            model: 3
            Rectangle {
                required property int index
                width: 3
                height: 5 + index * 4
                y: 13 - height
                anchors.bottom: parent.bottom
                radius: 1
                color: index < parent.level ? Theme.text : Theme.surfaceHighest
            }
        }
    }

    Column {
        id: col
        width: parent.width
        spacing: 10

        PHeader {
            width: parent.width
            title: "Wi-Fi"
            subtitle: !root.wifiOn ? "Off" : (root.current ? root.current.ssid : (root.wired ? "Ethernet connected" : "Not connected"))
            PToggle {
                checked: root.wifiOn
                onToggled: {
                    root.wifiOn = !root.wifiOn;
                    root.run(["nmcli", "radio", "wifi", root.wifiOn ? "on" : "off"]);
                }
            }
        }

        Text {
            visible: !root.wifiOn
            width: parent.width
            text: "Wi-Fi is turned off."
            color: Theme.textSecondary
            font.pixelSize: 13
            bottomPadding: 6
        }

        // password for a new secured network
        Rectangle {
            visible: root.askFor !== ""
            width: parent.width
            height: pwCol.implicitHeight + 20
            radius: 14
            color: Theme.surface

            Column {
                id: pwCol
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: "Password for " + root.askFor
                    color: Theme.text
                    font.pixelSize: 13
                }

                Rectangle {
                    width: parent.width
                    height: 34
                    radius: 10
                    color: Theme.surfaceHighest

                    TextInput {
                        id: pw
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        color: Theme.text
                        font.pixelSize: 13
                        clip: true
                        onAccepted: go.clicked()
                        Keys.onEscapePressed: { root.askFor = ""; pw.text = ""; }
                    }
                }

                Row {
                    spacing: 8
                    layoutDirection: Qt.RightToLeft
                    width: parent.width

                    Rectangle {
                        id: go
                        signal clicked()
                        width: 84; height: 30; radius: 10
                        color: Theme.gold
                        onClicked: {
                            const n = root.nets.find(x => x.ssid === root.askFor);
                            if (n && pw.text !== "") { root.connectTo(n, pw.text); pw.text = ""; }
                        }
                        Text { anchors.centerIn: parent; text: root.busy !== "" ? "..." : "Connect"; color: Theme.textOnGold; font.pixelSize: 12; font.weight: Font.DemiBold }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: go.clicked() }
                    }
                    Rectangle {
                        width: 70; height: 30; radius: 10
                        color: Theme.surfaceHighest
                        Text { anchors.centerIn: parent; text: "Cancel"; color: Theme.text; font.pixelSize: 12 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.askFor = ""; pw.text = ""; } }
                    }
                }
            }

            onVisibleChanged: if (visible) Qt.callLater(pw.forceActiveFocus)
        }

        Text {
            visible: root.error !== ""
            width: parent.width
            wrapMode: Text.WordWrap
            text: root.error
            color: Theme.red
            font.pixelSize: 12
        }

        ListView {
            id: list
            visible: root.wifiOn
            width: parent.width
            height: Math.min(contentHeight, 236)
            clip: true
            spacing: 2
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            model: root.nets

            delegate: PItem {
                id: row
                required property var modelData
                width: list.width
                height: 42
                selected: modelData.inUse
                onClicked: root.pick(modelData)

                Bars {
                    anchors.verticalCenter: parent.verticalCenter
                    signal: row.modelData.signal
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 26
                    width: parent.width - 26 - 92
                    elide: Text.ElideRight
                    text: row.modelData.ssid
                    color: Theme.text
                    font.pixelSize: 13
                    font.weight: row.modelData.inUse ? Font.DemiBold : Font.Normal
                }
                Text {
                    visible: !(row.modelData.inUse && row.hovered)
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    text: root.busy === row.modelData.ssid ? "Connecting..."
                          : (row.modelData.inUse ? "Connected"
                          : (row.modelData.known ? "Saved" : (row.modelData.secured ? "Secured" : "Open")))
                    color: row.modelData.inUse ? Theme.gold : Theme.textSecondary
                    font.pixelSize: 11
                }
                Rectangle {
                    visible: row.modelData.inUse && row.hovered
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    width: 78; height: 26; radius: 9
                    color: Theme.surfaceHighest
                    Text { anchors.centerIn: parent; text: "Disconnect"; color: Theme.text; font.pixelSize: 11 }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.run(["nmcli", "device", "disconnect", root.wifiDev])
                    }
                }
            }
        }

        Text {
            visible: root.wifiOn && root.loaded && root.nets.length === 0
            width: parent.width
            text: "No networks found."
            color: Theme.textSecondary
            font.pixelSize: 13
        }

        Item {
            visible: root.wifiOn
            width: parent.width
            height: 30

            Rectangle {
                width: 96; height: 28; radius: 10
                anchors.verticalCenter: parent.verticalCenter
                color: scanArea.containsMouse ? Theme.surfaceHigh : Theme.surface
                Text { anchors.centerIn: parent; text: "Scan again"; color: Theme.text; font.pixelSize: 12 }
                MouseArea {
                    id: scanArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { rescan.running = true; later.restart(); }
                }
            }
            Text {
                visible: root.wired
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "Ethernet connected"
                color: Theme.textSecondary
                font.pixelSize: 11
            }
        }
    }
}
