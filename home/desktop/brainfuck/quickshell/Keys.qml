import QtQuick

FocusScope {
    readonly property var groups: [
        ["Open", [["Super D", "App runner"], ["Super Tab", "Anatomy atlas"], ["Super I", "Case files"], ["Super M", "Morgue"], ["Super B", "Code bench"], ["Super W", "Wallpapers"], ["Super V", "Clipboard"], ["Super Shift C", "Pick a colour"], ["Super A", "Control centre"], ["Super /", "This sheet"]]],
        ["Windows", [["Super Return", "Terminal"], ["Super Q", "Close"], ["Super F", "Fullscreen"], ["Super Space", "Float"], ["Super H J K L", "Move focus"], ["Super Shift H J K L", "Move window"], ["Super drag", "Move or resize"]]],
        ["System", [["Super 1 to 6", "Go to workspace"], ["Super Shift 1 to 6", "Send window there"], ["Print", "Screenshot region"], ["Super Escape", "Lock"], ["Volume keys", "Volume"], ["Brightness keys", "Brightness"], ["Super Shift M", "Log out"]]]
    ]
    Row {
        x: 28; y: 24; spacing: 22
        Repeater {
            model: groups
            Column {
                id: col
                required property var modelData
                required property int index
                width: 222; spacing: 8
                opacity: 0
                SequentialAnimation on opacity { PauseAnimation { duration: col.index * 90 } NumberAnimation { to: 1; duration: 420 } }
                Txt { text: col.modelData[0]; font.family: Theme.display; font.pixelSize: 30 }
                Repeater {
                    model: col.modelData[1]
                    Column {
                        required property var modelData
                        width: col.width; spacing: 3
                        Row { spacing: 4
                            Repeater { model: modelData[0].split(" ")
                                Rectangle { required property string modelData; width: k.implicitWidth + 14; height: 22; radius: 5; color: Theme.surface; border.color: Theme.line
                                    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 2; radius: 2; color: Theme.line }
                                    Txt { id: k; anchors.centerIn: parent; text: parent.modelData; font.family: Theme.mono; font.pixelSize: 11 } } }
                        }
                        Txt { text: modelData[1]; color: Theme.dim; font.pixelSize: 13 }
                    }
                }
            }
        }
    }
}
