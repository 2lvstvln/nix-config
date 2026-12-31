import QtQuick
Column {
    id: lab
    property var file: null
    property var tape: []
    spacing: 6
    Txt { text: "Lab: scratch calculator. Use + - * / ^ ( )"; color: Theme.dim }
    Field {
        width: Math.min(lab.width, 420); hint: "e.g. 2^15 - 1"; input.font.family: Theme.mono; input.font.pixelSize: 18
        onAccepted: {
            if (!/^[0-9+\-*\/().^ e]+$/.test(text)) return
            try { lab.tape = lab.tape.concat(text + "  =  " + Function("return (" + text.replace(/\^/g, "**") + ")")()).slice(-4); text = "" } catch (x) {}
        }
    }
    Repeater { model: lab.tape; Txt { required property string modelData; text: modelData; font.family: Theme.mono; font.pixelSize: 13 } }
}
