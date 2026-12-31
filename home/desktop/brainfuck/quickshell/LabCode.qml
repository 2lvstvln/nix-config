import QtQuick
Column {
    id: lab
    property var file: null
    signal line(int n)
    spacing: 8
    Txt { text: "Lab: simplified reconstruction of the control logic."; color: Theme.dim }
    Rectangle {
        width: Math.min(lab.width, 640); height: rows.height + 20; radius: 12; color: Theme.surface
        Column { id: rows; x: 6; y: 10; width: parent.width - 12
            Repeater { model: lab.file && lab.file.code ? lab.file.code : []
                Rectangle { required property string modelData; required property int index; width: rows.width; height: 24; radius: 5; color: h.containsMouse ? Theme.raised : "transparent"
                    Txt { x: 8; anchors.verticalCenter: parent.verticalCenter; text: String(index + 1).padStart(2, " "); font.family: Theme.mono; font.pixelSize: 13; color: Theme.dim }
                    Txt { x: 44; anchors.verticalCenter: parent.verticalCenter; text: modelData; font.family: Theme.mono; font.pixelSize: 13 }
                    MouseArea { id: h; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: lab.line(parent.index + 1) } } }
        }
    }
}
