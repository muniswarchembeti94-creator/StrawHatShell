// StrawHat vertical shell (stage 3)
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screen brightness through brightnessctl (read from sysfs once the device is known).
// `available` stays false when brightnessctl or a backlight is missing.
Singleton {
    id: root

    property real percent: 0          // 0..1
    property bool available: false
    property string device: ""
    property real maxValue: 0
    property real lastSet: 0

    function setPercent(p) {
        root.percent = Math.max(0.01, Math.min(1, p));
        root.lastSet = Date.now();
        debounce.restart();
    }
    function step(delta) { root.setPercent(root.percent + delta); }
    function refresh() {
        if (getProc.running) getProc.running = false;
        getProc.running = true;
    }

    Process {
        id: getProc
        running: true
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            id: getOut
            onStreamFinished: {
                // e.g. "intel_backlight,backlight,5000,25%,20000"
                const f = getOut.text.trim().split(",");
                if (f.length >= 5) {
                    root.device = f[0];
                    root.maxValue = parseInt(f[4]) || 0;
                    root.percent = (parseInt(f[3]) || 0) / 100;
                    root.available = true;
                }
            }
        }
    }

    Process { id: setProc }

    Timer {
        id: debounce
        interval: 60
        onTriggered: {
            setProc.command = ["brightnessctl", "set", Math.round(root.percent * 100) + "%"];
            setProc.running = true;
        }
    }

    FileView {
        id: bl
        path: root.device !== "" ? "/sys/class/backlight/" + root.device + "/brightness" : ""
    }

    // follow changes made elsewhere (keys, other tools)
    Timer {
        interval: 1000
        running: root.available && root.maxValue > 0
        repeat: true
        onTriggered: {
            if (Date.now() - root.lastSet < 1500) return;
            bl.reload();
            const cur = parseInt(bl.text());
            if (!isNaN(cur)) root.percent = Math.max(0, Math.min(1, cur / root.maxValue));
        }
    }
}
