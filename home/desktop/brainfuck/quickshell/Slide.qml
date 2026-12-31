import QtQuick
Item {
    id: s
    property string label
    property real value: 0
    signal moved(real v)
    height: 36
    Rectangle { anchors.fill: parent; radius: 10; color: Theme.surface; clip: true
        Rectangle { height: parent.height; radius: 10; width: parent.width * Math.max(0, Math.min(1, s.value)); color: Theme.a(Theme.cool, 0.55); Behavior on width { NumberAnimation { duration: 120 } } } }
    Txt { x: 14; anchors.verticalCenter: parent.verticalCenter; text: s.label }
    Txt { anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; text: Math.round(s.value * 100) + "%"; font.family: Theme.mono; font.pixelSize: 12 }
    MouseArea { anchors.fill: parent; function at(x) { s.moved(Math.max(0, Math.min(1, x / width))) } onPressed: e => at(e.x); onPositionChanged: e => at(e.x); onWheel: w => s.moved(Math.max(0, Math.min(1, s.value + (w.angleDelta.y > 0 ? 0.05 : -0.05)))) }
}
