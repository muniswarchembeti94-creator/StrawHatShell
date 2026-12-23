pragma Singleton
import QtQuick
import Quickshell
import qs as StrawHat

// ZenoShell control pages use the existing StrawHat brightness state/service.
Singleton {
    readonly property real percent: StrawHat.BrightnessState.percent
    readonly property bool available: StrawHat.BrightnessState.available
    function refresh() { StrawHat.BrightnessState.refresh() }
    function setPercent(value) { StrawHat.BrightnessState.setPercent(value) }
}
