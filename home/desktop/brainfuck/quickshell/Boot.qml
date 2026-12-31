import QtQuick
// a real brainfuck program that prints the shell's name, run live at login
Rectangle {
    id: boot
    color: Theme.bg
    signal finished()
    property string code: ""
    property string out: ""
    property int pc: 0
    property int ptr: 0
    property var tape: [0, 0]
    property var jump: ({})
    Component.onCompleted: {
        let s = "++++++++[>++++++++<-]>++.", prev = 66
        for (const ch of "RAINFUCK") { const d = ch.charCodeAt(0) - prev; s += (d > 0 ? "+" : "-").repeat(Math.abs(d)) + "."; prev += d }
        const st = [], j = {}
        for (let i = 0; i < s.length; i++) { if (s[i] === "[") st.push(i); else if (s[i] === "]") { const a = st.pop(); j[a] = i; j[i] = a } }
        jump = j; code = s; run.start()
    }
    Timer {
        id: run; interval: 16; repeat: true
        onTriggered: {
            for (let k = 0; k < 4; k++) {
                if (boot.pc >= boot.code.length) { stop(); leave.start(); return }
                const c = boot.code[boot.pc], t = boot.tape
                if (c === ">") boot.ptr++; else if (c === "<") boot.ptr--
                else if (c === "+") t[boot.ptr]++; else if (c === "-") t[boot.ptr]--
                else if (c === ".") boot.out += String.fromCharCode(t[boot.ptr])
                else if (c === "[" && !t[boot.ptr]) boot.pc = boot.jump[boot.pc]
                else if (c === "]" && t[boot.ptr]) boot.pc = boot.jump[boot.pc]
                boot.pc++
            }
            boot.tapeChanged()
        }
    }
    SequentialAnimation { id: leave; PauseAnimation { duration: 500 }
        ParallelAnimation { NumberAnimation { target: title; property: "scale"; to: 1.25; duration: 500; easing.type: Easing.InCubic } NumberAnimation { target: boot; property: "opacity"; to: 0; duration: 550; easing.type: Easing.InOutQuad } }
        ScriptAction { script: boot.finished() } }
    Txt { id: title; anchors.centerIn: parent; text: boot.out; font.family: Theme.display; font.pixelSize: 120 }
    Txt { anchors.horizontalCenter: parent.horizontalCenter; anchors.top: title.bottom; font.family: Theme.mono; font.pixelSize: 13; color: Theme.dim; text: boot.code.substring(Math.max(0, boot.pc - 24), boot.pc) }
    Row { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: title.top; anchors.bottomMargin: 20; spacing: 8
        Repeater { model: 2; Rectangle { required property int index; width: 56; height: 40; radius: 8; color: boot.ptr === index ? Theme.accent : Theme.surface; Txt { anchors.centerIn: parent; text: boot.tape[index]; font.family: Theme.mono; color: boot.ptr === parent.index ? Theme.bg : Theme.text } } } }
    MouseArea { anchors.fill: parent; onClicked: boot.finished() }
}
