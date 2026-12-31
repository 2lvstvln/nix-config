import QtQuick
Item {
    id: f
    property alias text: input.text
    property alias input: input
    property string hint: ""
    signal accepted()
    implicitHeight: 48
    function grab() { input.forceActiveFocus() }
    TextInput {
        id: input
        anchors.fill: parent
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.text
        selectionColor: Theme.accent
        font.family: Theme.display
        font.pixelSize: 26
        clip: true
        onAccepted: f.accepted()
        cursorDelegate: Rectangle {
            width: 2; color: Theme.accent; visible: input.cursorVisible
            SequentialAnimation on opacity { loops: Animation.Infinite; PauseAnimation { duration: 500 } NumberAnimation { to: 0; duration: 180 } PauseAnimation { duration: 260 } NumberAnimation { to: 1; duration: 180 } }
        }
    }
    Txt { anchors.verticalCenter: parent.verticalCenter; visible: !input.text; text: f.hint; color: Theme.dim; font.family: Theme.display; font.italic: true; font.pixelSize: 26 }
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.line }
    Rectangle { anchors.bottom: parent.bottom; height: 2; width: input.activeFocus ? parent.width : 0; color: Theme.accent; Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } } }
}
