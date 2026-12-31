import QtQuick
import QtQuick.Shapes
// hand-drawn 24px line set
Item {
    id: i
    property string name
    property color color: Theme.text
    readonly property var paths: ({
        Launcher: "M4 4h6v6H4z M14 4h6v6h-6z M4 14h6v6H4z M14 17a3 3 0 1 0 6 0 3 3 0 1 0-6 0",
        Anatomy: "M10 4.5a2 2 0 1 0 4 0 2 2 0 1 0-4 0 M5 9c5 1.500 9 1.500 14 0 M12 10v5 M12 15l-3 6 M12 15l3 6",
        Detective: "M4 10.500a6.500 6.500 0 1 0 13 0 6.500 6.500 0 1 0-13 0 M15.500 15.500L21 21 M8 10.500c0-3.500 5-3.500 5 0v2",
        Morgue: "M10 14.500V5a2 2 0 0 1 4 0v9.500a4 4 0 1 1-4 0 M12 9v8",
        Bench: "M7 7h10v10H7z M10 3v4 M14 3v4 M10 17v4 M14 17v4 M3 10h4 M3 14h4 M17 10h4 M17 14h4",
        Walls: "M3 5h18v14H3z M3 16l5-5 5 5 3-3 5 4.500 M15 9.500a1.500 1.500 0 1 0 3 0 1.500 1.500 0 1 0-3 0",
        Colors: "M12 3C9 7 6 10.500 6 14a6 6 0 0 0 12 0c0-3.500-3-7-6-11z",
        Clip: "M8 5H6v16h12V5h-2 M9 3h6v4H9z M9 12h6 M9 16h4",
        Keys: "M3 6h18v12H3z M7 10h1 M11.500 10h1 M16 10h1 M7 14h10",
        Control: "M4 7h9 M17 7h3 M15 5v4 M4 17h3 M11 17h9 M9 15v4"
    })
    implicitWidth: 18; implicitHeight: 18
    Shape {
        width: 24; height: 24; anchors.centerIn: parent; scale: i.width / 24
        layer.enabled: true; layer.samples: 4
        ShapePath { strokeColor: i.color; strokeWidth: 1.6; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: i.paths[i.name] || "" } }
    }
}
