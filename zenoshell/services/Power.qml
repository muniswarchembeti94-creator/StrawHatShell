pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property bool opened: false

    function open() { opened = true }
    function close() { opened = false }
    function toggle() { opened = !opened }

    function run(action) {
        close()
        if (action === "lock") {
            Quickshell.execDetached(["sh", "-c",
                "if command -v swaylock >/dev/null; then exec swaylock -f; " +
                "elif command -v gtklock >/dev/null; then exec gtklock; " +
                "elif command -v hyprlock >/dev/null; then exec hyprlock; " +
                "else notify-send 'No screen locker installed'; fi"])
        } else if (action === "logout") {
            Quickshell.execDetached(["sh", "-c",
                "niri msg action quit --skip-confirmation || niri msg action quit"])
        } else if (action === "suspend") {
            Quickshell.execDetached(["systemctl", "suspend"])
        } else if (action === "reboot") {
            Quickshell.execDetached(["systemctl", "reboot"])
        } else if (action === "shutdown") {
            Quickshell.execDetached(["systemctl", "poweroff"])
        }
    }
}
