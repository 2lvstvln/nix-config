import QtQuick
// segmented control: one choice, one sliding thumb
Rectangle {
    id: s
    property var keys: []
    property var labels: keys
    property string value
    signal picked(string key)
    implicitHeight: 34; implicitWidth: row.width + 6; radius: 10; color: Theme.surface
    readonly property Item cur: rep.count, row.width, rep.itemAt(keys.indexOf(value))
    Rectangle { x: s.cur ? s.cur.x + 3 : 3; y: 3; height: 28; width: s.cur ? s.cur.width : 0; radius: 8; color: Theme.raised; border.color: Theme.line; visible: s.cur !== null
        Behavior on x { SpringAnimation { spring: 3.6; damping: 0.3; epsilon: 0.2 } } Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } } }
    Row { id: row; x: 3; y: 3
        Repeater { id: rep; model: s.keys
            Item { required property string modelData; required property int index; width: t.implicitWidth + 24; height: 28
                Txt { id: t; anchors.centerIn: parent; text: s.labels[parent.index]; font.pixelSize: 13; color: s.value === parent.modelData ? Theme.text : Theme.dim; Behavior on color { ColorAnimation { duration: 180 } } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: s.picked(parent.modelData) } } }
    }
}
