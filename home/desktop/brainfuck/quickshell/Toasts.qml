import QtQuick

Item {
    id: t
    readonly property alias column: col
    readonly property int count: model.count
    ListModel { id: model }
    Connections { target: Sys; function onToast(title, body) { model.insert(0, { title: title, body: body }); if (model.count > 4) model.remove(4) } }
    ListView {
        id: col
        anchors.right: parent.right; width: 340; height: contentHeight; spacing: 8
        model: model; interactive: false
        add: Transition { NumberAnimation { property: "x"; from: 380; to: 0; duration: 620; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
        remove: Transition { ParallelAnimation { NumberAnimation { property: "x"; to: 380; duration: 320; easing.type: Easing.InCubic } NumberAnimation { property: "opacity"; to: 0; duration: 300 } } }
        displaced: Transition { NumberAnimation { property: "y"; duration: 420; easing.type: Easing.OutExpo } }
        delegate: Rectangle {
            id: card
            required property string title
            required property string body
            required property int index
            width: 340; height: c.height + 26; radius: 12; color: Theme.surface; border.color: Theme.line; clip: true
            Column { id: c; x: 14; y: 11; width: parent.width - 28; spacing: 2
                Txt { width: parent.width; elide: Text.ElideRight; text: card.title }
                Txt { width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; visible: text !== ""; text: card.body; color: Theme.dim; font.pixelSize: 13 } }
            Rectangle { anchors.bottom: parent.bottom; height: 2; color: Theme.accent
                NumberAnimation on width { from: 340; to: 0; duration: 4500; paused: h.containsMouse; onFinished: model.remove(card.index) } }
            MouseArea { id: h; anchors.fill: parent; hoverEnabled: true; onClicked: model.remove(card.index) }
        }
    }
}
