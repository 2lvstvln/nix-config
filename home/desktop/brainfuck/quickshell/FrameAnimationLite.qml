import QtQuick
// FrameAnimation needs Qt 6.4+, this stays portable and only ticks while visible
Timer { signal tick(); interval: 16; repeat: true; onTriggered: tick() }
