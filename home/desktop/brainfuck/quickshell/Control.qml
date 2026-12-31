import QtQuick
import Quickshell.Io

FocusScope {
    id: root
    property real bright: 0.5
    readonly property var audio: Sys.sink ? Sys.sink.audio : null
    Process { running: true; command: ["sh", "-c", "brightnessctl -m | cut -d, -f4 | tr -d %"]; stdout: StdioCollector { onStreamFinished: if (text.trim()) root.bright = Number(text) / 100 } }
    Flickable {
        anchors.fill: parent; anchors.margins: 18
        contentHeight: col.height; clip: true; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: col; width: parent.width; spacing: 14
            Txt { text: "Vitals"; font.family: Theme.display; font.pixelSize: 28 }
            Rectangle {
                width: parent.width; height: 96; radius: 12; color: Theme.surface
                Canvas {
                    id: graph; anchors.fill: parent; anchors.margins: 8
                    property var h: Sys.cpuHist
                    onHChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d"); c.reset()
                        c.strokeStyle = Theme.line; c.lineWidth = 1
                        for (let y = 0; y <= 4; y++) { c.beginPath(); c.moveTo(0, y * height / 4); c.lineTo(width, y * height / 4); c.stroke() }
                        c.strokeStyle = Theme.accent; c.lineWidth = 2; c.beginPath()
                        h.forEach((v, i) => { const x = width - (h.length - 1 - i) * width / 79, y = height - v * (height - 4) - 2; i ? c.lineTo(x, y) : c.moveTo(x, y) })
                        c.stroke()
                    }
                }
                Txt { x: 12; y: 8; font.family: Theme.mono; font.pixelSize: 12; text: "cpu " + Math.round(Sys.cpu * 100) + "%   mem " + Math.round(Sys.mem * 100) + "%   " + Sys.temp + " °C" }
            }
            Slide { width: parent.width; label: "Volume"; value: root.audio ? root.audio.volume : 0; onMoved: v => { if (root.audio) { root.audio.muted = false; root.audio.volume = v } } }
            Slide { width: parent.width; label: "Brightness"; value: root.bright; onMoved: v => { root.bright = v; Sys.sh(["brightnessctl", "set", Math.max(2, Math.round(v * 100)) + "%"]) } }
            Rectangle {
                width: parent.width; height: 92; radius: 12; color: Theme.surface; visible: Sys.player !== null
                Image { x: 10; y: 10; width: 72; height: 72; source: Sys.player ? Sys.player.trackArtUrl : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true }
                Txt { x: 94; y: 12; width: parent.width - 108; elide: Text.ElideRight; text: Sys.player ? Sys.player.trackTitle : "" }
                Txt { x: 94; y: 32; width: parent.width - 108; elide: Text.ElideRight; text: Sys.player ? Sys.player.trackArtist : ""; color: Theme.dim; font.pixelSize: 13 }
                Row { x: 94; y: 54; spacing: 6
                    Btn { implicitHeight: 28; text: "Prev"; onHit: Sys.player.previous() }
                    Btn { implicitHeight: 28; text: Sys.player && Sys.player.isPlaying ? "Pause" : "Play"; onHit: Sys.player.togglePlaying() }
                    Btn { implicitHeight: 28; text: "Next"; onHit: Sys.player.next() }
                }
            }
            Txt { text: "Theme"; color: Theme.dim }
            Row { spacing: 8
                Repeater { model: Object.keys(Theme.all)
                    Rectangle { required property string modelData; readonly property var t: Theme.all[modelData]; readonly property bool on: Sys.store.theme === modelData
                        width: (col.width - 24) / 4; height: 56; radius: 10; color: t.bg; border.width: on ? 2 : 1; border.color: on ? Theme.accent : Theme.line; scale: on ? 1 : 0.95
                        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
                        Row { x: 9; y: 9; spacing: 3; Repeater { model: [t.accent, t.cool, t.warm]; Rectangle { required property string modelData; width: 9; height: 9; radius: 5; color: modelData } } }
                        Txt { x: 9; y: 30; text: parent.t.label; color: parent.t.text; font.pixelSize: 13 }
                        MouseArea { anchors.fill: parent; onClicked: Sys.put("theme", parent.modelData) } } }
            }
            Row { spacing: 8
                Btn { text: "Do not disturb"; active: Sys.dnd; onHit: Sys.dnd = !Sys.dnd }
                Btn { text: "Living backdrop"; active: Sys.store.living; onHit: Sys.put("living", !Sys.store.living) }
                Btn { text: "Shortcuts"; onHit: Sys.panel = "Keys" }
            }
            Txt { text: Sys.notifs.length ? "Notifications" : "No notifications."; color: Theme.dim }
            Repeater {
                model: Sys.notifs
                Rectangle {
                    required property var modelData
                    width: col.width; height: nc.height + 20; radius: 10; color: Theme.surface
                    Column { id: nc; x: 12; y: 10; width: parent.width - 44
                        Txt { width: parent.width; elide: Text.ElideRight; text: modelData.summary }
                        Txt { width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; text: modelData.body; color: Theme.dim; font.pixelSize: 13 } }
                    Txt { anchors.right: parent.right; anchors.rightMargin: 12; y: 10; text: "✕"; color: Theme.dim; MouseArea { anchors.fill: parent; anchors.margins: -10; onClicked: modelData.dismiss() } }
                }
            }
            Grid { columns: 3; spacing: 8
                Repeater { model: [["Lock", ["loginctl", "lock-session"]], ["Suspend", ["systemctl", "suspend"]], ["Log out", ["hyprctl", "dispatch", "hl.dsp.exit()"]], ["Reboot", ["systemctl", "reboot"]], ["Shut down", ["systemctl", "poweroff"]]]
                    Hold { required property var modelData; width: (col.width - 16) / 3; text: modelData[0]; onDone: { Sys.panel = ""; Sys.sh(modelData[1]) } } }
            }
            Txt { text: "Hold a power button until it fills."; color: Theme.dim; font.pixelSize: 12 }
        }
    }
}
