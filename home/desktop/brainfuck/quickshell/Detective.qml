import QtQuick
import Quickshell.Io
import "cases.js" as C

FocusScope {
    id: root
    property int at: 0
    readonly property var file: C.list[at]
    readonly property var blank: ({ seen: [], step: 0, penalty: 0, done: false, notes: "" })
    readonly property var st: Object.assign({}, blank, Sys.store.cases[file.id])
    readonly property bool ready: st.seen.length >= file.ex.length
    property string feedback: ""
    property bool hinted: false
    readonly property int solved: C.list.filter(c => Sys.store.cases[c.id] && Sys.store.cases[c.id].done).length
    function save(patch) { const all = Object.assign({}, Sys.store.cases); all[file.id] = Object.assign({}, st, patch); Sys.put("cases", all) }
    function norm(s) { return s.toLowerCase().replace(/[^a-z0-9.]/g, "").replace(/^\.+|\.+$/g, "") }
    function answer(value) {
        const q = file.qs[st.step]
        if (!norm(value)) return
        if (q.a.indexOf(Qt.md5(norm(value))) >= 0) {
            const step = st.step + 1
            feedback = ""; hinted = false
            save({ step: step, done: step >= file.qs.length })
            if (step >= file.qs.length) stamp.restart()
        } else { save({ penalty: st.penalty + 12 }); feedback = "The evidence does not support that. Look again."; shake.restart() }
    }
    function open(i) { at = i; feedback = ""; hinted = false; page.contentY = 0; arrive.restart() }

    Column {
        x: 16; y: 18; width: 260; spacing: 8
        Txt { text: "Case files"; font.family: Theme.display; font.pixelSize: 36; leftPadding: 8 }
        Txt { leftPadding: 8; color: Theme.dim; text: root.solved + " of " + C.list.length + " closed" }
        Rectangle { x: 8; width: 244; height: 4; radius: 2; color: Theme.line; Rectangle { height: 4; radius: 2; color: Theme.ok; width: parent.width * root.solved / C.list.length; Behavior on width { NumberAnimation { duration: 700; easing.type: Easing.OutExpo } } } }
        ListView {
            width: parent.width; height: root.height - 120; clip: true; model: C.list
            delegate: Rectangle {
                required property var modelData
                required property int index
                readonly property var p: Sys.store.cases[modelData.id]
                width: 260; height: 54; radius: 10; color: root.at === index ? Theme.raised : h.containsMouse ? Theme.surface : "transparent"
                Behavior on color { ColorAnimation { duration: 180 } }
                Txt { x: 12; y: 7; width: 215; elide: Text.ElideRight; text: modelData.title }
                Txt { x: 12; y: 29; font.pixelSize: 12; color: Theme.dim; text: modelData.field + ", " + "●".repeat(modelData.level) }
                Txt { anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; text: parent.p && parent.p.done ? "✓" : parent.p && parent.p.seen.length ? "…" : ""; color: Theme.ok; font.pixelSize: 18 }
                MouseArea { id: h; anchors.fill: parent; hoverEnabled: true; onClicked: root.open(parent.index) }
            }
        }
    }
    Rectangle { x: 290; width: 1; height: parent.height; color: Theme.line }

    Flickable {
        id: page
        x: 320; y: 0; width: parent.width - 350; height: parent.height
        contentHeight: body.height + 60; clip: true; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: body; y: 24; width: parent.width; spacing: 18
            NumberAnimation on opacity { id: arrive; from: 0; to: 1; duration: 450 }
            Txt { width: parent.width; wrapMode: Text.Wrap; text: root.file.title; font.family: Theme.display; font.pixelSize: 46; lineHeight: 0.9 }
            Txt { color: Theme.dim; text: root.file.place + ", " + root.file.year + ".  A real case. " + root.file.field + "." }
            Txt { width: Math.min(parent.width, 680); wrapMode: Text.Wrap; text: root.file.brief; font.family: Theme.display; font.pixelSize: 22; lineHeight: 1.1 }

            Txt { text: "Exhibits  " + root.st.seen.length + "/" + root.file.ex.length; color: Theme.dim }
            Grid {
                columns: 2; spacing: 10
                Repeater {
                    model: root.file.ex
                    Item {
                        id: ex
                        required property var modelData
                        required property int index
                        readonly property bool open: root.st.seen.indexOf(index) >= 0
                        width: (body.width - 10) / 2; height: Math.max(96, inner.implicitHeight + 50)
                        Rectangle {
                            anchors.fill: parent; radius: 12; color: ex.open ? Theme.surface : Theme.bg; border.color: ex.open ? Theme.line : Theme.dim
                            transform: Rotation { origin.x: ex.width / 2; axis { x: 0; y: 1; z: 0 } angle: ex.open ? 0 : 0.01; Behavior on angle { SequentialAnimation { NumberAnimation { from: -88; to: 0; duration: 620; easing.type: Easing.OutBack; easing.overshoot: 1.1 } } } }
                            Txt { x: 14; y: 12; text: ex.modelData.name; font.family: Theme.display; font.pixelSize: 21 }
                            Txt { anchors.right: parent.right; anchors.rightMargin: 14; y: 16; text: ex.modelData.kind; font.pixelSize: 12; color: Theme.warm }
                            Txt { id: inner; x: 14; y: 40; width: parent.width - 28; wrapMode: Text.Wrap; text: ex.open ? ex.modelData.body : "Sealed. Click to examine."; color: ex.open ? Theme.text : Theme.dim }
                            MouseArea { anchors.fill: parent; enabled: !ex.open; cursorShape: Qt.PointingHandCursor; onClicked: root.save({ seen: root.st.seen.concat(ex.index) }) }
                        }
                    }
                }
            }

            Loader {
                width: parent.width
                active: root.file.lab !== undefined
                source: active ? ({ map: "LabMap.qml", prints: "LabPrints.qml", code: "LabCode.qml", calc: "LabCalc.qml" })[root.file.lab] : ""
                onLoaded: { item.width = Qt.binding(() => body.width); item.file = Qt.binding(() => root.file); if (item.line) item.line.connect(n => { if (root.ready && root.st.step < root.file.qs.length && root.file.qs[root.st.step].type === "line") root.answer(String(n)) }) }
            }

            Txt { visible: !root.ready; color: Theme.warm; text: "Examine every exhibit before you give a finding." }
            Column {
                width: parent.width; spacing: 10; visible: root.ready
                Repeater {
                    model: Math.min(root.st.step, root.file.qs.length)
                    Txt { required property int index; width: body.width; wrapMode: Text.Wrap; color: Theme.ok; text: "✓  " + root.file.qs[index].q }
                }
                Column {
                    id: cur
                    readonly property var q: root.file.qs[Math.min(root.st.step, root.file.qs.length - 1)]
                    width: parent.width; spacing: 10; visible: !root.st.done
                    transform: Translate { id: nudge }
                    SequentialAnimation { id: shake; NumberAnimation { target: nudge; property: "x"; to: 14; duration: 50 } NumberAnimation { target: nudge; property: "x"; to: -11; duration: 70 } NumberAnimation { target: nudge; property: "x"; to: 6; duration: 70 } NumberAnimation { target: nudge; property: "x"; to: 0; duration: 90 } }
                    Txt { width: parent.width; wrapMode: Text.Wrap; text: cur.q.q; font.family: Theme.display; font.pixelSize: 26 }
                    Column { spacing: 6; visible: cur.q.type === "choice"
                        Repeater { model: cur.q.type === "choice" ? cur.q.options : []
                            Btn { required property string modelData; text: modelData; onHit: root.answer(modelData) } } }
                    Field { width: 340; visible: cur.q.type === "text"; hint: cur.q.ph || ""; onAccepted: { root.answer(text); text = "" } }
                    Txt { visible: cur.q.type === "line"; color: Theme.dim; text: "Click a line in the code above." }
                    Row { spacing: 10
                        Btn { text: "Hint (-8)"; visible: !root.hinted; onHit: { root.hinted = true; root.save({ penalty: root.st.penalty + 8 }) } }
                        Txt { anchors.verticalCenter: parent.verticalCenter; visible: root.hinted; text: cur.q.hint; color: Theme.warm }
                    }
                    Txt { text: root.feedback; color: Theme.accent; visible: text !== "" }
                }
            }

            Column {
                width: parent.width; spacing: 10; visible: root.st.done
                Item {
                    width: 330; height: 76
                    Rectangle {
                        id: seal; anchors.centerIn: parent; width: 300; height: 56; radius: 8; color: "transparent"; border.width: 3; border.color: Theme.accent; rotation: -4
                        Txt { anchors.centerIn: parent; text: "Case closed, " + Math.max(10, 100 - root.st.penalty) + " points"; color: Theme.accent; font.family: Theme.display; font.pixelSize: 26 }
                        ParallelAnimation { id: stamp
                            NumberAnimation { target: seal; property: "scale"; from: 3.2; to: 1; duration: 420; easing.type: Easing.InQuart }
                            NumberAnimation { target: seal; property: "opacity"; from: 0; to: 1; duration: 300 }
                            NumberAnimation { target: seal; property: "rotation"; from: 14; to: -4; duration: 420; easing.type: Easing.InQuart } }
                    }
                }
                Txt { width: Math.min(parent.width, 680); wrapMode: Text.Wrap; text: root.st.done ? Qt.atob(root.file.debrief) : ""; font.family: Theme.display; font.pixelSize: 21; lineHeight: 1.1 }
                Txt { text: "Read the record"; color: Theme.dim }
                Repeater { model: root.file.src
                    Txt { required property string modelData; width: body.width; elide: Text.ElideRight; text: modelData; color: Theme.cool; font.pixelSize: 13
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Sys.sh(["xdg-open", parent.modelData]) } } }
                Btn { text: "Reopen case"; onHit: root.save(root.blank) }
            }

            Txt { text: "Your notebook"; color: Theme.dim }
            Rectangle {
                width: parent.width; height: Math.max(90, note.contentHeight + 24); radius: 12; color: Theme.surface; border.color: note.activeFocus ? Theme.warm : Theme.line
                TextEdit { id: note; anchors.fill: parent; anchors.margins: 12; wrapMode: TextEdit.Wrap; color: Theme.text; font.family: Theme.ui; font.pixelSize: 15; selectByMouse: true
                    property string owner: root.file.id
                    onOwnerChanged: text = root.st.notes
                    Component.onCompleted: text = root.st.notes
                    onActiveFocusChanged: if (!activeFocus && text !== root.st.notes) root.save({ notes: text }) }
            }
        }
    }
}
