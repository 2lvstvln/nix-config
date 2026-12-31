import QtQuick

// One surface grows out of the bar capsule. A shared header switches panels in place.
Item {
    id: stage
    property rect from: Qt.rect(width / 2 - 100, 6, 200, 30)
    property string current: ""
    readonly property alias panel: loader.item
    readonly property bool open: Sys.panel !== ""
    readonly property var nav: [["Launcher", "Apps"], ["Anatomy", "Anatomy"], ["Detective", "Cases"], ["Morgue", "Morgue"], ["Bench", "Bench"], ["Walls", "Walls"], ["Clip", "Clipboard"], ["Colors", "Colour"], ["Keys", "Keys"]]
    readonly property var sizes: ({ Launcher: [860, 580], Clip: [860, 580], Colors: [860, 580], Keys: [860, 640], Control: [440, 800], Walls: [1280, 820], Anatomy: [1600, 1000], Morgue: [1500, 940], Detective: [1420, 960], Bench: [1060, 720] })
    readonly property var size: sizes[current] || [600, 400]
    readonly property int head: current === "Control" ? 0 : 54
    readonly property real tw: Math.min(size[0], width - 40)
    readonly property real th: Math.min(size[1], height - 66)
    readonly property real tx: current === "Control" ? width - tw - 12 : (width - tw) / 2
    readonly property real ty: current === "Control" ? 52 : Math.max(52, (height - th + 40) / 2)
    function sync() {
        if (Sys.panel) { drop.stop(); current = Sys.panel; loader.source = Sys.panel + ".qml" }
        else drop.restart()
    }
    Component.onCompleted: sync()
    Connections { target: Sys; function onPanelChanged() { stage.sync() } }
    Timer { id: drop; interval: 500; onTriggered: { loader.source = ""; stage.current = "" } }

    Rectangle { anchors.fill: parent; color: "#050807"; opacity: stage.open ? (Theme.dark ? 0.55 : 0.28) : 0; Behavior on opacity { NumberAnimation { duration: 420 } } }
    MouseArea { anchors.fill: parent; enabled: stage.open; onClicked: Sys.panel = "" }

    component Morph: Behavior { NumberAnimation { duration: 560; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.18, 1.12, 0.32, 1, 1, 1] } }
    // soft layered shadow for depth
    Repeater { model: 6
        Rectangle { required property int index; x: surface.x - (index + 1) * 4; y: surface.y - (index + 1) * 4 + 14; width: surface.width + (index + 1) * 8; height: surface.height + (index + 1) * 8; radius: surface.radius + (index + 1) * 4; color: "#000"; opacity: surface.opacity * (Theme.dark ? 0.07 : 0.025) } }
    Rectangle {
        id: surface
        x: stage.open ? stage.tx : stage.from.x
        y: stage.open ? stage.ty : stage.from.y
        width: stage.open ? stage.tw : stage.from.width
        height: stage.open ? stage.th : stage.from.height
        radius: stage.open ? 20 : 15
        color: Theme.bg
        opacity: stage.open ? 1 : 0
        clip: true
        Morph on x {}
        Morph on y {}
        Morph on width {}
        Morph on height {}
        Behavior on radius { NumberAnimation { duration: 500 } }
        Behavior on opacity { NumberAnimation { duration: stage.open ? 120 : 380; easing.type: Easing.InQuad } }
        MouseArea { anchors.fill: parent }
        Loader {
            id: loader
            width: stage.tw; height: stage.th - stage.head
            x: (surface.width - width) / 2; y: stage.head
            focus: true
            opacity: 0
            onLoaded: { item.forceActiveFocus(); enter.restart() }
            NumberAnimation on opacity { id: enter; running: false; from: 0; to: 1; duration: 420; easing.type: Easing.OutQuad }
            transform: [ Translate { y: (1 - loader.opacity) * 22 }, Scale { origin.x: loader.width / 2; origin.y: 0; xScale: 0.975 + loader.opacity * 0.025; yScale: xScale } ]
            Keys.onEscapePressed: Sys.panel = ""
        }
        Item {
            id: header
            width: parent.width; height: stage.head; visible: height > 0
            Rectangle { anchors.fill: parent; radius: surface.radius; color: Theme.surface }
            Rectangle { y: surface.radius; width: parent.width; height: parent.height - y; color: Theme.surface }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.line }
            readonly property Item cur: tabs.count, row.width, tabs.itemAt(stage.nav.findIndex(n => n[0] === stage.current))
            readonly property bool roomy: width > 820
            Row {
                id: row; anchors.centerIn: parent; spacing: 2
                Repeater { id: tabs; model: stage.nav
                    Item { id: tab; required property var modelData; readonly property bool on: stage.current === modelData[0]
                        width: header.roomy || on ? lab.implicitWidth + 48 : 40; height: 54
                        Behavior on width { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
                        Icon { x: header.roomy || tab.on ? 12 : 11; anchors.verticalCenter: parent.verticalCenter; name: tab.modelData[0]; color: tab.on ? Theme.accent : area.containsMouse ? Theme.text : Theme.dim; scale: area.containsMouse ? 1.15 : 1; Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack } } }
                        Txt { id: lab; x: 36; anchors.verticalCenter: parent.verticalCenter; visible: header.roomy || tab.on; text: tab.modelData[1]; font.pixelSize: 14; color: tab.on ? Theme.text : Theme.dim }
                        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Sys.panel = tab.modelData[0] } } }
            }
            Rectangle { x: header.cur ? row.x + header.cur.x + 10 : 0; width: header.cur ? header.cur.width - 20 : 0; anchors.bottom: parent.bottom; height: 2; radius: 1; color: Theme.accent; visible: header.cur !== null
                Behavior on x { SpringAnimation { spring: 3.2; damping: 0.3; epsilon: 0.2 } } Behavior on width { SpringAnimation { spring: 3.2; damping: 0.32; epsilon: 0.2 } } }
        }
        Rectangle { anchors.fill: parent; radius: parent.radius; color: "transparent"; border.color: Theme.line }
        ShaderEffect { anchors.fill: parent; property real amount: Theme.dark ? 0.035 : 0.05; property size res: Qt.size(width, height); property real radius: surface.radius; fragmentShader: Sys.asset("shaders/grain.frag.qsb") }
    }
}
