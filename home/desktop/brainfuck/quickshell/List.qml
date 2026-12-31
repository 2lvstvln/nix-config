import QtQuick
// keyboard list with a sprung highlight and staggered arrival
ListView {
    id: l
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: 220
    highlightResizeDuration: 0
    highlight: Rectangle {
        radius: 10; color: Theme.raised
        Rectangle { width: 3; height: parent.height - 18; radius: 2; anchors.verticalCenter: parent.verticalCenter; x: 4; color: Theme.accent }
    }
    populate: Transition {
        id: pop
        SequentialAnimation {
            PropertyAction { property: "opacity"; value: 0 }
            PauseAnimation { duration: Math.min(pop.ViewTransition.index, 10) * 28 }
            ParallelAnimation {
                NumberAnimation { property: "opacity"; to: 1; duration: 260 }
                NumberAnimation { property: "x"; from: 28; to: 0; duration: 480; easing.type: Easing.OutExpo }
            }
        }
    }
    displaced: Transition { NumberAnimation { properties: "x,y"; duration: 260; easing.type: Easing.OutCubic } NumberAnimation { property: "opacity"; to: 1 } }
}
