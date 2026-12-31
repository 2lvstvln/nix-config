import QtQuick

Item {
    id: bg
    property string wall: Sys.store.wall
    property real p: 0
    readonly property bool mixing: swap.running || p === 1
    function url(w) { return !w ? "" : w.startsWith("file:") ? w : "file://" + w }
    onWallChanged: { swap.stop(); p = 0; next.source = url(wall); if (!wall) cur.source = ""; else if (next.status === Image.Ready) swap.restart() }
    Component.onCompleted: cur.source = url(wall)
    Item {
        id: prior
        anchors.fill: parent
        Rectangle { anchors.fill: parent; color: Theme.bg }

        ShaderEffect {
            anchors.fill: parent
            visible: cur.status !== Image.Ready
            property real time: 0
            property real mode: Theme.p.living
            property real aspect: width / Math.max(1, height)
            property color base: Theme.bg
            property color c1: Theme.cool
            property color c2: Theme.accent
            fragmentShader: Sys.asset("shaders/living.frag.qsb")
            Timer { interval: 33; repeat: true; running: parent.visible && Sys.store.living; onTriggered: parent.time += 0.033 }
        }
        Image { id: cur; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; clip: true
            onStatusChanged: if (status === Image.Ready && bg.p === 1) bg.p = 0 }
    }
    Image { id: next; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; clip: true; visible: false
        onStatusChanged: if (status === Image.Ready && bg.wall && bg.p === 0 && source != cur.source) swap.restart() }
    ShaderEffectSource { id: a; sourceItem: prior; live: bg.mixing }
    ShaderEffectSource { id: b; sourceItem: next; live: bg.mixing }
    ShaderEffect {
        anchors.fill: parent
        visible: bg.mixing
        property variant fromTex: a
        property variant toTex: b
        property real p: bg.p
        property real aspect: width / Math.max(1, height)
        property color edge: Theme.cool
        fragmentShader: Sys.asset("shaders/reveal.frag.qsb")
    }
    NumberAnimation { id: swap; target: bg; property: "p"; from: 0; to: 1; duration: 1500; easing.type: Easing.InOutCubic; onFinished: cur.source = next.source }

    // lens vignette so wallpapers sit behind the windows
    ShaderEffect { anchors.fill: parent; visible: bg.wall !== ""; property real amount: 0.02; property size res: Qt.size(width, height); property real radius: 0; fragmentShader: Sys.asset("shaders/grain.frag.qsb") }
    Column {
        x: 48; anchors.bottom: parent.bottom; anchors.bottomMargin: 40
        property date now: new Date()
        id: clk
        Timer { interval: 1000; running: true; repeat: true; onTriggered: clk.now = new Date() }
        Txt { text: Qt.formatDateTime(clk.now, "HH:mm"); font.family: Theme.display; font.pixelSize: 132; color: bg.wall ? "#f4efe2" : Theme.text; style: Text.Raised; styleColor: "#60000000" }
        Txt { text: Qt.formatDateTime(clk.now, "dddd, d MMMM yyyy"); font.pixelSize: 20; color: bg.wall ? "#f4efe2" : Theme.dim; style: Text.Raised; styleColor: "#60000000" }
    }
}
