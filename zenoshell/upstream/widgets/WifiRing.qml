import QtQuick
import qs.theme
import qs.services

// Wi-Fi and battery in one: the wifi icon inside the battery ring (the same as the Island style)
Item {
    id: root

    property int size: 32
    property color ringBase: Theme.foreground

    width: size
    height: size

    Glyph {
        anchors.centerIn: parent
        kind: "wifi"
        level: Network.level
        size: Math.round(root.size * 0.5)
        color: Network.wifiOn ? (Network.connected ? Theme.accent : Theme.foreground) : Theme.muted
    }

    Canvas {
        id: ring
        anchors.fill: parent
        visible: Battery.present

        property real pct: Battery.percent
        property color tone: Battery.tone
        onPctChanged: requestPaint()
        onToneChanged: requestPaint()
        onVisibleChanged: requestPaint()
        onWidthChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            const c = width / 2
            const r = c - 2.5
            const start = -Math.PI / 2
            ctx.lineWidth = 2.2
            ctx.lineCap = "round"
            ctx.strokeStyle = Qt.rgba(root.ringBase.r, root.ringBase.g, root.ringBase.b, 0.18)
            ctx.beginPath()
            ctx.arc(c, c, r, 0, Math.PI * 2)
            ctx.stroke()
            if (pct > 0.005) {
                ctx.strokeStyle = tone
                ctx.beginPath()
                ctx.arc(c, c, r, start, start + Math.PI * 2 * Math.min(1, pct))
                ctx.stroke()
            }
        }
    }
}
