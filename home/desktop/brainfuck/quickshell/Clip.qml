import QtQuick
import Quickshell.Io

FocusScope {
    id: root
    property var items: []
    property bool arm: false
    function load() { lister.running = true }
    Component.onCompleted: load()
    Process { id: lister; command: ["cliphist", "list"]; stdout: StdioCollector { onStreamFinished: root.items = text.split("\n").filter(l => l) } }
    Timer { id: reload; interval: 150; onTriggered: root.load() }
    function use(l) { if (!l) return; Sys.sh(["sh", "-c", 'printf %s "$1" | cliphist decode | wl-copy', "_", l]); Sys.panel = "" }
    function del(l) { if (!l) return; Sys.sh(["sh", "-c", 'printf %s "$1" | cliphist delete', "_", l]); reload.restart() }
    Field {
        id: q; x: 26; y: 16; width: parent.width - 180; focus: true; input.focus: true
        hint: "Search clipboard"
        onAccepted: root.use(list.model[list.currentIndex])
        input.Keys.onDownPressed: list.incrementCurrentIndex()
        input.Keys.onUpPressed: list.decrementCurrentIndex()
        input.Keys.onPressed: e => { if (e.key === Qt.Key_Delete) { root.del(list.model[list.currentIndex]); e.accepted = true } }
    }
    Btn { anchors.right: parent.right; anchors.rightMargin: 24; y: 24; text: root.arm ? "Really wipe?" : "Wipe all"; active: root.arm
        onHit: { if (root.arm) { Sys.sh(["cliphist", "wipe"]); reload.restart() } root.arm = !root.arm } }
    List {
        id: list
        x: 14; y: 80; width: parent.width - 28; height: parent.height - 116
        model: root.items.filter(l => l.toLowerCase().includes(q.text.toLowerCase()))
        delegate: Item {
            id: row
            required property string modelData
            required property int index
            readonly property string ident: modelData.split("\t")[0]
            readonly property string body: modelData.replace(/^\d+\t/, "")
            readonly property bool picture: /\[\[ binary data .*(png|jpe?g|bmp|gif|webp)/.test(body)
            width: list.width; height: picture ? 96 : 44
            Process {
                running: row.picture
                command: ["sh", "-c", 'mkdir -p /tmp/brainfuck-clip && printf %s "$1" | cliphist decode > "/tmp/brainfuck-clip/$2"', "_", row.modelData, row.ident]
                onExited: pic.source = "file:///tmp/brainfuck-clip/" + row.ident
            }
            Image { id: pic; x: 18; y: 8; width: 150; height: 80; fillMode: Image.PreserveAspectFit; horizontalAlignment: Image.AlignLeft; asynchronous: true; sourceSize.height: 160 }
            Rectangle { visible: /^#[0-9a-fA-F]{6}$/.test(row.body); x: 18; anchors.verticalCenter: parent.verticalCenter; width: 22; height: 22; radius: 6; color: visible ? row.body : "transparent" }
            Txt { x: row.picture ? 184 : /^#[0-9a-fA-F]{6}$/.test(row.body) ? 52 : 18; width: parent.width - x - 44; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; text: row.body
                font.family: /[{};=<>]|^\$ /.test(row.body) ? Theme.mono : Theme.ui; color: row.picture ? Theme.dim : Theme.text }
            MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: list.currentIndex = row.index; onClicked: root.use(row.modelData) }
            Txt { anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter; text: "✕"; color: Theme.dim; visible: list.currentIndex === row.index
                MouseArea { anchors.fill: parent; anchors.margins: -10; onClicked: root.del(row.modelData) } }
        }
    }
    Txt { x: 26; anchors.bottom: parent.bottom; anchors.bottomMargin: 12; color: Theme.dim; font.pixelSize: 12; text: root.items.length ? root.items.length + " entries. Enter copies, Delete removes." : "Nothing copied yet. Copy something and it appears here." }
}
