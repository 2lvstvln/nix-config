import QtQuick
Item {
    id: o
    property string label
    property real value
    property bool shown: false
    Connections { target: Sys; function onOsd(l, v) { o.label = l; o.value = v; o.shown = true; hide.restart() } }
    Timer { id: hide; interval: 1300; onTriggered: o.shown = false }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: o.shown ? 8 : parent.height + 4
        Behavior on y { SpringAnimation { spring: 3.4; damping: 0.32 } }
        width: 300; height: 46; radius: 23; color: Theme.surface; border.color: Theme.line; clip: true
        Rectangle { x: 4; y: 4; height: 38; radius: 19; width: 38 + 254 * Math.min(1, o.value); color: Theme.a(Theme.accent, 0.75); Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } } }
        Txt { x: 20; anchors.verticalCenter: parent.verticalCenter; text: o.label }
        Txt { anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; text: Math.round(o.value * 100) + "%"; font.family: Theme.mono; font.pixelSize: 13 }
    }
}
