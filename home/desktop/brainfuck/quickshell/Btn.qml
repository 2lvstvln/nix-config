import QtQuick
Rectangle {
    id: b
    property alias text: label.text
    property bool active: false
    property color tone: Theme.accent
    property color dot: "transparent"   // set for layer toggles: a legend dot instead of a loud fill
    readonly property bool toggle: dot.a > 0
    signal hit()
    implicitWidth: label.implicitWidth + (toggle ? 38 : 28)
    implicitHeight: 34
    radius: 9
    color: active && !toggle ? tone : Theme.a(Theme.raised, m.containsMouse ? 1 : active || !toggle ? 0.75 : 0)
    border.width: toggle && !active ? 1 : 0
    border.color: Theme.line
    opacity: enabled ? 1 : 0.4
    scale: m.pressed ? 0.96 : 1
    clip: true
    Behavior on color { ColorAnimation { duration: 160 } }
    Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 2.4 } }
    Rectangle { id: ink; width: 0; height: width; radius: width / 2; color: Theme.text; opacity: 0
        ParallelAnimation { id: ripple
            NumberAnimation { target: ink; property: "width"; from: 8; to: b.width * 2.4; duration: 480; easing.type: Easing.OutCubic }
            NumberAnimation { target: ink; property: "opacity"; from: 0.22; to: 0; duration: 520 } }
        transform: Translate { x: m.cx - ink.width / 2; y: m.cy - ink.width / 2 } }
    Rectangle { visible: b.toggle; x: 12; anchors.verticalCenter: parent.verticalCenter; width: 8; height: 8; radius: 4; color: b.active ? b.dot : "transparent"; border.color: b.dot; border.width: 1.5 }
    Txt { id: label; anchors.verticalCenter: parent.verticalCenter; x: b.toggle ? 27 : (parent.width - width) / 2; font.pixelSize: 14
        color: b.toggle ? (b.active ? Theme.text : Theme.dim) : !b.active ? Theme.text : (b.tone.r * 0.3 + b.tone.g * 0.59 + b.tone.b * 0.11) > 0.45 ? "#111614" : "#fff8ee" }
    MouseArea { id: m; property real cx; property real cy; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onPressed: e => { cx = e.x; cy = e.y; ripple.restart() } onClicked: b.hit() }
}
