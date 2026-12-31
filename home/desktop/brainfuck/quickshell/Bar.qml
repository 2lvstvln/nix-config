import QtQuick
import QtQuick.Shapes

Item {
    id: bar
    implicitHeight: 42
    property int workspace: 1
    property var occupied: []
    property date now: new Date()
    signal go(int n)
    readonly property alias capsule: cap
    Timer { interval: 1000; running: true; repeat: true; onTriggered: bar.now = new Date() }
    Rectangle { anchors.fill: parent; color: Theme.surface }
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.line }

    // workspaces drawn as a short run of vertebrae
    Row {
        x: 14; anchors.verticalCenter: parent.verticalCenter; spacing: 4
        Repeater {
            model: 6
            Item {
                id: v
                required property int index
                readonly property bool here: bar.workspace === index + 1
                readonly property bool used: bar.occupied.indexOf(index + 1) >= 0
                width: here ? 40 : 20; height: 24
                Behavior on width { SpringAnimation { spring: 3.6; damping: 0.28; epsilon: 0.2 } }
                Rectangle { anchors.centerIn: parent; width: parent.width; height: v.here ? 12 : 8; radius: 3; color: v.here ? Theme.accent : v.used ? Theme.dim : Theme.line
                    Behavior on height { NumberAnimation { duration: 260 } } Behavior on color { ColorAnimation { duration: 260 } } }
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: parent.width * 0.45; height: v.here ? 22 : 15; radius: 2; color: Theme.a(v.here ? Theme.accent : Theme.dim, v.here ? 0.45 : 0.18); Behavior on height { NumberAnimation { duration: 260 } } }
                Txt { anchors.centerIn: parent; text: v.index + 1; visible: v.here; font.family: Theme.mono; font.pixelSize: 10; color: Theme.bg }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: bar.go(v.index + 1) }
            }
        }
    }
    Row {
        x: 206; anchors.verticalCenter: parent.verticalCenter; spacing: 4
        Repeater {
            model: [["Anatomy", "Anatomy"], ["Detective", "Cases"], ["Morgue", "Morgue"], ["Bench", "Bench"], ["Walls", "Walls"]]
            Rectangle {
                id: d; required property var modelData; readonly property bool on: Sys.panel === modelData[0]
                height: 30; radius: 9; width: dm.containsMouse || on ? dl.implicitWidth + 44 : 32; clip: true
                color: on ? Theme.a(Theme.accent, 0.18) : dm.containsMouse ? Theme.raised : "transparent"
                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 180 } }
                Icon { x: 7; anchors.verticalCenter: parent.verticalCenter; name: d.modelData[0]; color: d.on ? Theme.accent : Theme.text }
                Txt { id: dl; x: 33; anchors.verticalCenter: parent.verticalCenter; text: d.modelData[1]; font.pixelSize: 13 }
                MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Sys.toggle(d.modelData[0]) }
            }
        }
    }

    Rectangle {
        id: cap
        anchors.centerIn: parent
        height: 30; radius: 15
        width: Math.min(360, capRow.implicitWidth + 36)
        color: hover.containsMouse ? Theme.raised : Theme.surface
        border.color: Theme.line
        clip: true
        Behavior on width { SpringAnimation { spring: 3; damping: 0.3; epsilon: 0.2 } }
        Behavior on color { ColorAnimation { duration: 200 } }
        Row {
            id: capRow; anchors.centerIn: parent; spacing: 12
            Txt { text: Qt.formatDateTime(bar.now, "HH:mm"); font.family: Theme.mono; anchors.verticalCenter: parent.verticalCenter }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.dim
                width: Math.min(implicitWidth, 220); elide: Text.ElideRight
                text: Sys.player && Sys.player.isPlaying ? Sys.player.trackTitle : Qt.formatDateTime(bar.now, "dddd d MMMM")
            }
        }
        MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Sys.toggle("Control") }
    }

    Row {
        anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; spacing: 16
        Canvas {
            id: ecg
            width: 110; height: 26; anchors.verticalCenter: parent.verticalCenter
            property real shift: 0
            property color ink: Theme.accent
            onPaint: {
                const c = getContext("2d"); c.reset(); c.strokeStyle = ink; c.lineWidth = 1.4; c.beginPath()
                for (let x = 0; x < width; x++) {
                    const p = ((x + shift) % 55) / 55; let y = 16
                    if (p > .1 && p < .22) y -= 3 * Math.sin((p - .1) / .12 * Math.PI)
                    else if (p >= .31 && p < .36) y -= 13
                    else if (p >= .36 && p < .41) y += 6
                    else if (p > .55 && p < .75) y -= 4 * Math.sin((p - .55) / .2 * Math.PI)
                    x ? c.lineTo(x, y) : c.moveTo(x, y)
                }
                c.stroke()
            }
            Timer { interval: 50; running: true; repeat: true; onTriggered: { ecg.shift += 2 + Sys.cpu * 5; ecg.requestPaint() } }
        }
        Txt { anchors.verticalCenter: parent.verticalCenter; font.family: Theme.mono; font.pixelSize: 12; text: Math.round(Sys.cpu * 100) + "% cpu  " + Math.round(Sys.mem * 100) + "% mem" }
        Row {
            visible: Sys.bat >= 0; spacing: 6; anchors.verticalCenter: parent.verticalCenter
            Rectangle { width: 30; height: 12; radius: 6; color: "transparent"; border.color: Theme.dim; anchors.verticalCenter: parent.verticalCenter
                Rectangle { x: 2; y: 2; height: 8; radius: 4; width: Math.max(6, 26 * Sys.bat / 100); color: Sys.charging ? Theme.ok : Sys.bat < 20 ? Theme.accent : Theme.cool; Behavior on width { NumberAnimation { duration: 600 } } } }
            Txt { text: Sys.bat + "%"; font.family: Theme.mono; font.pixelSize: 12 }
        }
        Rectangle { width: 14; height: 14; radius: 7; anchors.verticalCenter: parent.verticalCenter; color: Sys.store.inks.length ? Sys.store.inks[0] : Theme.warm; border.color: Theme.text
            MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: Sys.toggle("Colors") } }
        Rectangle { width: 34; height: 30; radius: 9; anchors.verticalCenter: parent.verticalCenter; color: cm.containsMouse || Sys.panel === "Control" ? Theme.raised : "transparent"
            Icon { anchors.centerIn: parent; name: "Control" }
            Rectangle { visible: Sys.notifs.length > 0; x: parent.width - 9; y: 3; width: 7; height: 7; radius: 4; color: Theme.accent }
            MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Sys.toggle("Control") } }
    }
}
