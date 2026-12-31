import QtQuick
import QtQuick3D
import "anatomy.js" as A

FocusScope {
    id: root
    readonly property var skin: A.parts[0]
    readonly property real midZ: skin.c[2]
    property var body: null
    property var seen: ({})
    property var log: []
    property bool filed: false
    property var result: []
    property int points: 0
    property real roll: 0
    property real press: 0
    property real yaw: 0
    property real guess: 12
    property string movedGuess: ""
    property string colourGuess: ""
    readonly property var tally: Object.assign({ done: 0, total: 0, best: 0 }, Sys.store.morgue)
    Behavior on roll { NumberAnimation { duration: 1500; easing.type: Easing.InOutCubic } }

    function rnd(a, b) { return a + Math.random() * (b - a) }
    function fresh() {
        const windows = [[1, 3], [3, 8], [8, 12], [14, 22], [24, 40]], w = windows[Math.floor(Math.random() * windows.length)]
        const t = rnd(w[0], w[1]), room = Math.round(rnd(13, 23)), prone = Math.random() < 0.4
        const moved = t >= 14 && Math.random() < 0.5, heater = Math.random() < 0.22
        const downBack = !prone
        body = { t: t, room: room, prone: prone, moved: moved, heater: heater,
                 temp: Math.max(room + 0.2, 37 - 0.83 * t + rnd(-0.3, 0.3)).toFixed(1),
                 side: (moved ? !downBack : downBack) ? 1 : -1 }
        seen = ({}); log = []; filed = false; press = 0; movedGuess = ""; colourGuess = ""; guess = 12
        roll = prone ? 180 : 0
        drawer.restart()
    }
    function rigor(t) {
        return t < 2 ? "Jaw and limbs move freely." : t < 6 ? "The jaw is stiff and the neck resists. The knees still bend easily." : t < 12 ? "Jaw and arms are rigid. The legs resist but still give."
             : t < 24 ? "The whole body is rigid. No joint bends without force." : t < 36 ? "The jaw has loosened again. The legs are still stiff." : "Limp everywhere. No stiffness."
    }
    function note(key, text) {
        if (seen[key]) return
        const s = Object.assign({}, seen); s[key] = true; seen = s
        log = log.concat(text)
    }
    function act(key) {
        if (!body || filed) return
        const b = body
        if (key === "scene") note(key, "Scene: room at " + b.room + " °C. Body found " + (b.prone ? "face down" : "on its back") + ". " + (b.heater ? "An old gas heater with a blocked vent stands nearby." : "Windows shut, nothing else of note."))
        else if (key === "temp") { mercury.restart(); note(key, "Core temperature " + b.temp + " °C. Textbook rule: about 0.83 °C lost per hour from 37, until near room temperature.") }
        else if (key === "rigor") note(key, "Rigor test: " + rigor(b.t))
        else if (key === "turn") { roll += 180; note(key, "Body rolled. Compare which side carries the lividity with how it was found.") }
        else if (key === "press") {
            // make sure the dependent side faces the camera, then press it
            const want = b.side === 1
            if ((Math.round(roll / 180) % 2 !== 0) !== want) roll += 180
            thumbing.restart()
            note(key, b.t < 8 ? "Thumb pressure leaves a clearly pale mark: the colour still moves." : b.t < 12 ? "Pressure pales the colour only faintly and incompletely." : "Pressure changes nothing: the lividity is fixed.")
        } else if (key === "belly") note(key, b.t < 22 ? "No green discolouration of the abdomen." : "Green discolouration over the right lower abdomen.")
    }
    function file() {
        if (!body || filed || !movedGuess || !colourGuess) return
        const b = body, tol = b.t < 4 ? 1.5 : b.t < 12 ? 3 : b.t < 24 ? 5 : 8, off = Math.abs(guess - b.t)
        const time = off <= tol ? 50 : off <= tol * 2 ? 25 : 0
        const moved = (movedGuess === "Yes") === b.moved ? 30 : 0
        const colour = (colourGuess === "Possible CO") === b.heater ? 20 : 0
        points = time + moved + colour
        result = [
            "True interval: about " + b.t.toFixed(1) + " hours. Yours: " + guess.toFixed(0) + " (" + time + "/50).",
            "Temperature, rigor, blanching and the abdomen should agree. One clue alone is weak.",
            (b.moved ? "Moved: yes. Fixed lividity is on the side that was not downward where it was found." : "Moved: no. Lividity matches the position it was found in.") + " (" + moved + "/30)",
            (b.heater ? "Cherry pink lividity with a faulty heater points to carbon monoxide; toxicology must confirm. Cold and cyanide can look similar." : "Purple lividity is ordinary hypostasis.") + " (" + colour + "/20)"
        ]
        filed = true
        Sys.put("morgue", { done: tally.done + 1, total: tally.total + points, best: Math.max(tally.best, points) })
    }
    Component.onCompleted: fresh()

    Column {
        x: 24; y: 22; width: 268; spacing: 10
        Txt { text: "Morgue"; font.family: Theme.display; font.pixelSize: 40 }
        Txt { width: parent.width; wrapMode: Text.Wrap; color: Theme.dim; text: "Gather the signs, then file your report. Every body is new." }
        Txt { color: Theme.dim; topPadding: 8; text: "Examine" }
        Repeater {
            model: [["scene", "Read the scene"], ["temp", "Take core temperature"], ["rigor", "Test jaw and limbs"], ["turn", "Turn the body over"], ["press", "Press the skin"], ["belly", "Inspect the abdomen"]]
            Btn { required property var modelData; width: 268; implicitHeight: 40; text: modelData[1] + (root.seen[modelData[0]] ? "  ✓" : ""); enabled: !root.filed; onHit: root.act(modelData[0]) }
        }
        // thermometer
        Item {
            width: parent.width; height: 54; opacity: root.seen.temp ? 1 : 0.25
            Rectangle { x: 16; y: 20; width: 236; height: 10; radius: 5; color: Theme.surface; border.color: Theme.line }
            Rectangle { id: hg; x: 16; y: 22; height: 6; radius: 3; color: Theme.accent; width: 0 }
            Rectangle { x: 4; y: 13; width: 24; height: 24; radius: 12; color: Theme.accent }
            Txt { anchors.right: parent.right; anchors.rightMargin: 16; y: 34; font.family: Theme.mono; font.pixelSize: 12; text: root.seen.temp && root.body ? root.body.temp + " °C" : "-- °C" }
            NumberAnimation { id: mercury; target: hg; property: "width"; from: 0; to: root.body ? 236 * Math.max(0.03, (root.body.temp - 10) / 30) : 0; duration: 2200; easing.type: Easing.OutCubic }
        }
    }

    View3D {
        id: view
        x: 310; y: 0; width: parent.width - 310 - 360; height: parent.height
        environment: SceneEnvironment { backgroundMode: SceneEnvironment.Transparent; antialiasingMode: SceneEnvironment.MSAA; antialiasingQuality: SceneEnvironment.High; tonemapMode: SceneEnvironment.TonemapModeFilmic }
        Node {
            eulerRotation: Qt.vector3d(-64, root.yaw, 0)
            Behavior on eulerRotation { PropertyAnimation { duration: 80 } }
            PerspectiveCamera { z: 250 * Math.max(1, 1.05 * view.height / Math.max(1, view.width)); fieldOfView: 40; fieldOfViewOrientation: PerspectiveCamera.Horizontal; clipNear: 1; clipFar: 2000 }
        }
        DirectionalLight { eulerRotation: Qt.vector3d(-72, -20, 0); brightness: 1.05; color: "#fff2e0"; ambientColor: "#242a29" }
        DirectionalLight { eulerRotation: Qt.vector3d(-18, 110, 0); brightness: 0.45; color: "#8fc0bc" }
        DirectionalLight { eulerRotation: Qt.vector3d(-14, -160, 0); brightness: 0.55; color: "#ffd2b0" }
        Model { source: "#Cube"; position: Qt.vector3d(0, -17, 0); scale: Qt.vector3d(1.94, 0.05, 0.82); materials: PrincipledMaterial { baseColor: "#59625f"; metalness: 0.85; roughness: 0.42 } }
        Model { source: "#Cube"; position: Qt.vector3d(0, -20, 0); scale: Qt.vector3d(2.0, 0.04, 0.88); materials: PrincipledMaterial { baseColor: "#2b3130"; metalness: 0.9; roughness: 0.3 } }
        Node {
            id: slab
            property real enter: 0
            x: enter
            y: Math.abs(Math.sin(root.roll * Math.PI / 180)) * 30
            eulerRotation.x: root.roll
            Node { eulerRotation.y: 90
                Node { eulerRotation.x: -90
                    Model {
                        position: Qt.vector3d(-root.skin.c[0], -root.skin.c[1], -root.skin.c[2])
                        source: Sys.asset("anatomy/" + root.skin.id + ".mesh")
                        materials: CustomMaterial {
                            property real midZ: root.midZ
                            property real side: root.body ? root.body.side : 1
                            property real livor: root.body ? Math.max(0, Math.min(1, (root.body.t - 0.4) / 8)) : 0
                            property color livorTint: root.body && root.body.heater ? "#b9324a" : "#4b1f45"
                            property real press: root.press
                            property vector3d pressAt: Qt.vector3d(7, 122, 0)
                            property real green: root.body ? Math.max(0, Math.min(1, (root.body.t - 20) / 18)) : 0
                            property vector3d greenAt: Qt.vector3d(-8, 98, root.midZ + 8)
                            property real marble: root.body ? Math.max(0, Math.min(1, (root.body.t - 30) / 10)) : 0
                            shadingMode: CustomMaterial.Shaded
                            cullMode: Material.NoCulling
                            vertexShader: Sys.asset("shaders/body.vert")
                            fragmentShader: Sys.asset("shaders/body.frag")
                        }
                    }
                }
            }
        }
        NumberAnimation { id: drawer; target: slab; property: "enter"; from: -340; to: 0; duration: 1100; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease }
    }
    SequentialAnimation { id: thumbing; PauseAnimation { duration: 1500 } NumberAnimation { target: root; property: "press"; to: 1; duration: 350 } PauseAnimation { duration: 900 }
        NumberAnimation { target: root; property: "press"; to: root.body && root.body.t >= 8 ? 0 : 0.55; duration: 1600 } }
    MouseArea { anchors.fill: view; property real px; onPressed: e => px = e.x; onPositionChanged: e => { root.yaw = Math.max(-70, Math.min(70, root.yaw - (e.x - px) * 0.3)); px = e.x } }
    Txt { anchors.horizontalCenter: view.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 12; color: Theme.dim; font.pixelSize: 12; text: "Simplified teaching model. Real timings vary widely with body, clothing and climate." }

    Flickable {
        anchors.right: parent.right; anchors.rightMargin: 24; y: 22; width: 318; height: parent.height - 40
        contentHeight: rep.height; clip: true; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: rep; width: parent.width; spacing: 10
            Txt { font.family: Theme.mono; font.pixelSize: 12; color: Theme.dim; text: "reports " + root.tally.done + "   average " + (root.tally.done ? Math.round(root.tally.total / root.tally.done) : 0) + "   best " + root.tally.best }
            Txt { text: "Findings"; font.family: Theme.display; font.pixelSize: 26 }
            Txt { visible: root.log.length === 0; color: Theme.dim; text: "Nothing recorded yet." }
            Repeater { model: root.log
                Rectangle { required property string modelData; width: rep.width; height: f.height + 18; radius: 10; color: Theme.surface
                    Rectangle { width: 3; height: parent.height - 16; radius: 2; x: 7; y: 8; color: Theme.warm }
                    Txt { id: f; x: 20; y: 9; width: parent.width - 30; wrapMode: Text.Wrap; text: parent.modelData; font.pixelSize: 13 }
                    NumberAnimation on x { from: 60; to: 0; duration: 520; easing.type: Easing.OutExpo } } }
            Column {
                width: parent.width; spacing: 10; visible: !root.filed
                Txt { text: "Your report"; font.family: Theme.display; font.pixelSize: 26; topPadding: 8 }
                Slide { width: parent.width; label: "Hours since death: " + root.guess.toFixed(0); value: root.guess / 48; onMoved: v => root.guess = Math.round(v * 48) }
                Txt { text: "Was the body moved?"; color: Theme.dim }
                Seg { keys: ["No", "Yes"]; value: root.movedGuess; onPicked: k => root.movedGuess = k }
                Txt { text: "Lividity colour suggests"; color: Theme.dim }
                Seg { keys: ["Ordinary", "Possible CO"]; value: root.colourGuess; onPicked: k => root.colourGuess = k }
                Btn { width: parent.width; implicitHeight: 42; active: true; enabled: root.movedGuess !== "" && root.colourGuess !== ""; text: "File report"; onHit: root.file() }
            }
            Column {
                width: parent.width; spacing: 10; visible: root.filed
                Txt { text: root.points + " / 100"; font.family: Theme.display; font.pixelSize: 54; color: root.points >= 80 ? Theme.ok : root.points >= 50 ? Theme.warm : Theme.accent }
                Repeater { model: root.filed ? root.result : []
                    Txt { required property string modelData; width: rep.width; wrapMode: Text.Wrap; text: modelData; font.pixelSize: 14 } }
                Btn { width: parent.width; implicitHeight: 42; active: true; text: "Next body"; onHit: root.fresh() }
            }
        }
    }
}
