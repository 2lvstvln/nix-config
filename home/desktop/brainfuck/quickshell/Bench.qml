import QtQuick

FocusScope {
    id: root
    property string tab: "Brainfuck"
    // interpreter
    property var tape: ({})
    property int ptr: 0
    property int pc: 0
    property int steps: 0
    property string out: ""
    property string status: ""
    property var jump: ({})
    property string program: ""
    property int inAt: 0
    property int goal: 0
    readonly property var goals: [
        { name: "Print the letter A", out: "A" }, { name: "Print Hi", out: "Hi" },
        { name: "Add 3 and 4, leave 7 in cell 0", cell: 7 }, { name: "Echo the input twice", echo: true }, { name: "Print 0123456789", out: "0123456789" }]
    function reset() {
        running.stop(); tape = ({}); ptr = 0; pc = 0; steps = 0; out = ""; status = ""; inAt = 0
        program = code.text.replace(/[^+\-<>.,\[\]]/g, "")
        const st = [], j = {}
        for (let i = 0; i < program.length; i++) {
            if (program[i] === "[") st.push(i)
            else if (program[i] === "]") { if (!st.length) { status = "Unmatched ] at instruction " + (i + 1); return false } const a = st.pop(); j[a] = i; j[i] = a }
        }
        if (st.length) { status = "Unmatched [ at instruction " + (st[0] + 1); return false }
        jump = j; return program.length > 0
    }
    function step() {
        if (pc >= program.length) { finish(); return false }
        const c = program[pc], v = tape[ptr] || 0, t = tape
        if (c === ">") ptr++
        else if (c === "<") ptr = Math.max(0, ptr - 1)
        else if (c === "+") t[ptr] = (v + 1) % 256
        else if (c === "-") t[ptr] = (v + 255) % 256
        else if (c === ".") out = (out + String.fromCharCode(v)).slice(-400)
        else if (c === ",") t[ptr] = inAt < feed.text.length ? feed.text.charCodeAt(inAt++) % 256 : 0
        else if (c === "[" && !v) pc = jump[pc]
        else if (c === "]" && v) pc = jump[pc]
        pc++; steps++; tapeChanged()
        if (steps > 200000) { running.stop(); status = "Stopped after 200000 steps. Is there an endless loop?"; return false }
        return true
    }
    function finish() {
        running.stop()
        const g = goals[goal]
        const ok = g.out !== undefined ? out === g.out : g.cell !== undefined ? (tape[0] || 0) === g.cell && program.indexOf("+") >= 0 : feed.text.length > 0 && out === feed.text + feed.text
        status = ok ? "Challenge passed in " + steps + " steps, " + program.length + " instructions." : "Finished in " + steps + " steps. Challenge not met yet."
    }
    Timer { id: running; interval: 16; repeat: true; onTriggered: { for (let i = 0; i < 4; i++) if (!root.step()) break } }

    // resistor drill
    readonly property var bandColors: ["#111111", "#7b4a22", "#d32f2f", "#f57c00", "#fdd835", "#388e3c", "#1e65c9", "#7b3fb0", "#8a8a8a", "#f5f5f5"]
    property var res: [4, 7, 2]
    property int combo: 0
    property string verdict: ""
    function roll() { res = [1 + Math.floor(Math.random() * 9), Math.floor(Math.random() * 10), Math.floor(Math.random() * 6)] }
    function guess(s) {
        const m = s.trim().toLowerCase().match(/^([0-9.]+)\s*([km]?)/); if (!m) return
        const v = Number(m[1]) * (m[2] === "k" ? 1e3 : m[2] === "m" ? 1e6 : 1), real = (res[0] * 10 + res[1]) * Math.pow(10, res[2])
        if (Math.abs(v - real) < 0.001) { combo++; verdict = "Correct: " + real + " Ω ±5%"; roll() } else { combo = 0; verdict = "Not quite. Read two digits, then the multiplier." }
    }

    Row { x: 24; y: 18; spacing: 10
        Txt { text: "Bench"; font.family: Theme.display; font.pixelSize: 36; rightPadding: 14 }
        Repeater { model: ["Brainfuck", "Resistors"]; Btn { required property string modelData; anchors.verticalCenter: parent.verticalCenter; text: modelData; active: root.tab === modelData; onHit: root.tab = modelData } }
    }
    Item {
        x: 24; y: 80; width: parent.width - 48; height: parent.height - 100; visible: root.tab === "Brainfuck"
        Flow { id: gl; width: parent.width; spacing: 6
            Repeater { model: root.goals; Btn { required property var modelData; required property int index; text: modelData.name; active: root.goal === index; tone: Theme.cool; onHit: { root.goal = index; root.status = "" } } } }
        Rectangle { id: ed; y: gl.height + 10; width: parent.width; height: 130; radius: 12; color: Theme.surface; border.color: code.activeFocus ? Theme.warm : Theme.line
            TextEdit { id: code; anchors.fill: parent; anchors.margins: 12; focus: true; wrapMode: TextEdit.WrapAnywhere; color: Theme.text; font.family: Theme.mono; font.pixelSize: 17; text: "++++++++[>++++++++<-]>+."; selectByMouse: true; clip: true } }
        Row { id: ctl; y: ed.y + ed.height + 10; spacing: 8
            Btn { text: "Run"; active: true; onHit: if (root.reset()) running.start() }
            Btn { text: "Step"; onHit: { if (root.program !== code.text.replace(/[^+\-<>.,\[\]]/g, "") || root.steps === 0) root.reset(); root.step() } }
            Btn { text: "Reset"; onHit: root.reset() }
            Field { id: feed; width: 180; height: 32; hint: "input"; input.font.pixelSize: 16; input.font.family: Theme.mono }
        }
        Row { y: ctl.y + 54; spacing: 5
            Repeater { model: 14
                Rectangle { required property int index; readonly property int cell: Math.max(0, root.ptr - 7) + index; readonly property bool here: cell === root.ptr
                    width: (ed.width - 65) / 14; height: 64; radius: 8; color: here ? Theme.accent : Theme.surface; scale: here ? 1.12 : 1
                    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } } Behavior on color { ColorAnimation { duration: 120 } }
                    Txt { anchors.centerIn: parent; text: root.tape[parent.cell] || 0; font.family: Theme.mono; font.pixelSize: 18; color: parent.here ? Theme.bg : Theme.text }
                    Txt { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 3; text: parent.cell; font.pixelSize: 9; color: parent.here ? Theme.bg : Theme.dim } } }
        }
        Txt { y: ctl.y + 140; width: parent.width; wrapMode: Text.WrapAnywhere; font.family: Theme.mono; font.pixelSize: 28; text: root.out || " "; color: Theme.ok }
        Txt { y: ctl.y + 190; width: parent.width; wrapMode: Text.Wrap; text: root.status || "Eight instructions: > < + - . , [ ]"; color: root.status.startsWith("Challenge passed") ? Theme.ok : Theme.dim }
    }
    Item {
        x: 24; y: 90; width: parent.width - 48; height: parent.height - 110; visible: root.tab === "Resistors"
        Rectangle { y: 70; width: parent.width; height: 4; color: Theme.dim }
        Rectangle { id: bodyR; anchors.horizontalCenter: parent.horizontalCenter; y: 20; width: 460; height: 104; radius: 46; color: "#d8b98a"
            Repeater { model: [root.res[0], root.res[1], root.res[2], -1]
                Rectangle { required property int modelData; required property int index; x: [80, 150, 220, 345][index]; width: 34; height: 104; color: modelData < 0 ? "#c9a227" : root.bandColors[modelData]; Behavior on color { ColorAnimation { duration: 500 } } } }
        }
        Field { y: 160; anchors.horizontalCenter: parent.horizontalCenter; width: 300; hint: "ohms, e.g. 4.7k"; onAccepted: { root.guess(text); text = "" } }
        Txt { y: 230; anchors.horizontalCenter: parent.horizontalCenter; text: root.verdict || "Read the bands left to right. Gold is tolerance." }
        Txt { y: 262; anchors.horizontalCenter: parent.horizontalCenter; color: Theme.dim; text: "Streak " + root.combo + ".  Black 0, brown 1, red 2 … grey 8, white 9." }
    }
}
