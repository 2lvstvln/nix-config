import QtQuick
// destructive actions need a held press; the fill shows how far along it is
Rectangle {
    id: h
    property string text
    property real fill: 0
    signal done()
    height: 40; radius: 10; color: Theme.surface; border.color: Theme.line; clip: true
    Rectangle { width: parent.width * h.fill; height: parent.height; color: Theme.a(Theme.accent, 0.8) }
    Txt { anchors.centerIn: parent; text: h.text }
    NumberAnimation { id: up; target: h; property: "fill"; to: 1; duration: 800; onFinished: if (h.fill >= 1) h.done() }
    NumberAnimation { id: down; target: h; property: "fill"; to: 0; duration: 250 }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onPressed: { down.stop(); up.start() } onReleased: { up.stop(); down.start() } onCanceled: { up.stop(); down.start() } }
}
