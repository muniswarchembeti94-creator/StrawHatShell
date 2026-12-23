// StrawHat vertical shell (stage 3)
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CPU temperature plus a short history of CPU / temperature / RAM for the system panel.
// CPU and RAM percentages come from Stats.qml; only the temperature is read here.
// The sensor is picked in this order: x86_pkg_temp thermal zone, coretemp / k10temp hwmon,
// then the hottest thermal zone. 0 means no sensor was found.
Singleton {
    id: root

    property int temp: 0
    readonly property bool hasTemp: temp > 0
    readonly property int historyLength: 30
    property var cpuHist: []
    property var ramHist: []
    property var tempHist: []

    readonly property string script:
        'S="${SYSROOT:-/sys}"; t=""; ' +
        'for z in "$S"/class/thermal/thermal_zone*; do ' +
        '  [ "$(cat "$z/type" 2>/dev/null)" = x86_pkg_temp ] && t=$(cat "$z/temp" 2>/dev/null) && break; ' +
        'done; ' +
        'if [ -z "$t" ]; then for h in "$S"/class/hwmon/hwmon*; do ' +
        '  case "$(cat "$h/name" 2>/dev/null)" in coretemp|k10temp|zenpower) t=$(cat "$h/temp1_input" 2>/dev/null); break;; esac; ' +
        'done; fi; ' +
        'if [ -z "$t" ]; then t=$(cat "$S"/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1); fi; ' +
        'echo $(( ${t:-0} / 1000 ))'

    function push(arr, v) {
        const out = arr.slice(-(root.historyLength - 1));
        out.push(v);
        return out;
    }

    Process {
        id: proc
        command: ["sh", "-c", root.script]
        stdout: StdioCollector {
            id: out
            onStreamFinished: {
                const v = parseInt(out.text.trim());
                root.temp = isNaN(v) ? 0 : v;
                root.cpuHist = root.push(root.cpuHist, Stats.cpuPercent);
                root.ramHist = root.push(root.ramHist, Stats.ramPercent);
                root.tempHist = root.push(root.tempHist, root.temp);
            }
        }
    }

    Timer {
        interval: Config.statsIntervalMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!proc.running) proc.running = true
    }
}
