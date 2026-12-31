import QtQuick

FocusScope {
    id: root
    property color ink: Sys.store.inks.length ? Sys.store.inks[0] : "#ff6150"
    Behavior on ink { ColorAnimation { duration: 500 } }
    readonly property color target: Sys.store.inks.length ? Sys.store.inks[0] : "#ff6150"
    function hex(c) { return "#" + [c.r, c.g, c.b].map(v => Math.round(v * 255).toString(16).padStart(2, "0")).join("") }
    function lin(v) { return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4) }
    function lum(c) { return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b) }
    function contrast(a, b) { const x = lum(a), y = lum(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05) }
    function oklch(c) {
        const r = lin(c.r), g = lin(c.g), b = lin(c.b)
        const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b), m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b), s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
        const L = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s, A = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s, B = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s
        return "oklch(" + (L * 100).toFixed(1) + "% " + Math.hypot(A, B).toFixed(3) + " " + ((Math.atan2(B, A) * 180 / Math.PI + 360) % 360).toFixed(1) + ")"
    }
    function rgb(c) { return "rgb(" + [c.r, c.g, c.b].map(v => Math.round(v * 255)).join(", ") + ")" }
    function hsl(c) { return "hsl(" + Math.round(Math.max(0, c.hslHue) * 360) + ", " + Math.round(c.hslSaturation * 100) + "%, " + Math.round(c.hslLightness * 100) + "%)" }
    function turn(c, d) { return Qt.hsla((Math.max(0, c.hslHue) + d + 1) % 1, c.hslSaturation, c.hslLightness, 1) }

    Rectangle {
        x: 20; y: 20; width: 250; height: parent.height - 40; radius: 14; color: root.ink
        Txt { x: 18; anchors.bottom: parent.bottom; anchors.bottomMargin: 52; text: root.hex(root.target); font.family: Theme.display; font.pixelSize: 40; color: root.lum(root.ink) > 0.3 ? "#101010" : "#ffffff" }
        Txt { x: 20; anchors.bottom: parent.bottom; anchors.bottomMargin: 24; font.pixelSize: 13; color: root.lum(root.ink) > 0.3 ? "#101010" : "#ffffff"
            text: "Contrast  white " + root.contrast(root.target, Qt.rgba(1, 1, 1, 1)).toFixed(2) + "   black " + root.contrast(root.target, Qt.rgba(0, 0, 0, 1)).toFixed(2) }
    }
    Column {
        x: 294; y: 20; width: parent.width - 314; spacing: 14
        Row { spacing: 8
            Btn { text: "Pick from screen"; active: true; onHit: Sys.pick() }
            Btn { text: "Use as accent"; onHit: { Sys.put("wallInk", root.hex(root.target)); Sys.put("accent", true) } }
            Btn { text: "Theme accent"; onHit: Sys.put("accent", false) }
        }
        Repeater {
            model: [root.hex(root.target), root.rgb(root.target), root.hsl(root.target), root.oklch(root.target)]
            Rectangle {
                required property string modelData
                width: parent.width; height: 38; radius: 9; color: m.containsMouse ? Theme.raised : Theme.surface
                Behavior on color { ColorAnimation { duration: 150 } }
                Txt { x: 14; anchors.verticalCenter: parent.verticalCenter; text: modelData; font.family: Theme.mono; font.pixelSize: 14 }
                Txt { anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; text: "Copy"; color: Theme.dim; font.pixelSize: 12 }
                MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: Sys.copy(modelData) }
            }
        }
        Txt { text: "Harmonies: complement, analogous, triad"; color: Theme.dim; font.pixelSize: 13 }
        Row {
            spacing: 6
            Repeater {
                model: [0, 0.5, -0.083, 0.083, 0.333, 0.667]
                Rectangle { required property real modelData; readonly property color c: root.turn(root.target, modelData); width: 62; height: 46; radius: 9; color: c; scale: h.containsMouse ? 1.1 : 1; Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack } }
                    MouseArea { id: h; anchors.fill: parent; hoverEnabled: true; onClicked: Sys.copy(root.hex(parent.c)) } }
            }
        }
        Txt { text: Sys.store.inks.length ? "History" : "Picked colours are kept here."; color: Theme.dim; font.pixelSize: 13 }
        Flow {
            width: parent.width; spacing: 6
            Repeater {
                model: Sys.store.inks
                Rectangle { required property string modelData; width: 30; height: 30; radius: 15; color: modelData; border.color: Theme.line
                    MouseArea { anchors.fill: parent; onClicked: Sys.put("inks", [modelData].concat(Sys.store.inks.filter(i => i !== modelData))) } }
            }
        }
    }
}
