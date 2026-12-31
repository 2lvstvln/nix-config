import QtQuick
import QtQuick3D
import "anatomy.js" as A

FocusScope {
    id: root
    readonly property var parts: A.parts
    readonly property var names: ({ bone: "Skeleton", muscle: "Muscles", organ: "Organs", brain: "Brain", nerve: "Nerves", artery: "Arteries", vein: "Veins" })
    // legend colours match the tissue they stand for, desaturated so the UI never competes with the body
    readonly property var tones: ({ bone: "#cdbd9a", muscle: "#b25248", organ: "#c07b64", brain: "#c49aa0", nerve: "#d4bd72", artery: "#d0503f", vein: "#7179c4", skin: "#8fb3ab" })
    property var layers: ({ bone: true, muscle: false, organ: true, brain: true, nerve: true, artery: true, vein: true })
    property bool skin: true
    property string mode: "Explore"
    property int sel: -1
    property real explode: 0
    property real yaw: 18
    property real pitch: -4
    property var target: Qt.vector3d(0, 85, -6)
    property real dist: 270
    property bool spin: true
    property bool alive: true
    // cardiac cycle at 72 bpm ("lub" then "dub") and breathing at 14 per minute
    property real beat: 0
    property real breath: 0
    property real clock: 0
    FrameAnimationLite {
        running: root.visible && root.alive && root.mode === "Explore"
        onTick: {
            root.clock += 0.016
            const c = root.clock % 0.833, bump = (at, w) => Math.exp(-Math.pow((c - at) / w, 2))
            root.beat = bump(0.08, 0.045) + 0.6 * bump(0.36, 0.05)
            root.breath = (1 - Math.cos(root.clock * 1.466)) / 2
        }
    }
    // quiz state
    property int goal: -1
    property var options: []
    property int revealed: 1
    property int picked: -1
    property bool answered: false
    property int streak: 0
    property int score: 0
    property int asked: 0

    Behavior on explode { NumberAnimation { duration: 900; easing.type: Easing.OutElastic; easing.amplitude: 0.6; easing.period: 0.8 } }
    Behavior on target { PropertyAnimation { duration: 900; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } }
    Behavior on dist { NumberAnimation { duration: 900; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } }

    Component.onCompleted: flight.start()
    ParallelAnimation { id: flight
        NumberAnimation { target: root; property: "yaw"; from: -140; to: 18; duration: 1900; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease }
        NumberAnimation { target: rig; property: "lift"; from: -70; to: 0; duration: 1900; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease }
        NumberAnimation { target: cam; property: "fieldOfView"; from: 70; to: 40; duration: 1900; easing.type: Easing.OutCubic } }
    function indexOf(id) { return parts.findIndex(p => p.id === id) }
    function focusOn(i) { const p = parts[i]; target = Qt.vector3d(p.c[0], p.c[1], p.c[2]); dist = Math.max(38, Math.min(280, p.r * 4.4)); spin = false }
    function home() { target = Qt.vector3d(0, 85, -6); dist = 270 }
    function choose(i) { sel = i; if (i >= 0) focusOn(i); else home() }
    function setMode(m) { mode = m; sel = -1; goal = -1; score = 0; asked = 0; streak = 0; explode = 0; home(); if (m !== "Explore") ask() }
    function shuffle(a) { a = a.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); const t = a[i]; a[i] = a[j]; a[j] = t } return a }
    // structures you miss come back more often
    function ask() {
        const missed = Sys.store.missed
        const pool = parts.map((p, i) => i).filter(i => i !== goal && parts[i].system !== "skin" && layers[parts[i].system])
        if (!pool.length) return
        const weights = pool.map(i => 1 + 3 * (missed[parts[i].id] || 0))
        let r = Math.random() * weights.reduce((a, b) => a + b, 0), k = 0
        while (r > weights[k]) r -= weights[k++]
        goal = pool[k]; answered = false; picked = -1; revealed = 1
        const sys = parts[goal].system
        let near = shuffle(parts.map((p, i) => i).filter(i => i !== goal && parts[i].system === sys))
        if (near.length < 3) near = near.concat(shuffle(pool.filter(i => i !== goal && near.indexOf(i) < 0)))
        options = shuffle([goal].concat(near.slice(0, 3)))
        sel = -1
        spin = false
        if (mode === "Name it") focusOn(goal); else frame()
    }
    function answer(i) {
        if (answered || goal < 0 || i < 0) return
        answered = true; picked = i; asked++
        const ok = i === goal, id = parts[goal].id, m = Object.assign({}, Sys.store.missed)
        if (ok) { score += 4 - revealed; streak++; if (m[id]) m[id]--; if (streak > Sys.store.best) Sys.put("best", streak) }
        else { streak = 0; m[id] = Math.min(4, (m[id] || 0) + 1) }
        Sys.put("missed", m); if (mode === "Name it") focusOn(goal)
    }
    // Find it: nested structures fly apart so that every candidate can be clicked
    readonly property var spreadBy: ({ brain: 1.7, organ: 0.7, muscle: 0.15, bone: 0.15, nerve: 0.1, artery: 0.1, vein: 0.1 })
    property var centre: [0, 85, -6]
    function frame() {
        const sys = parts[goal].system, set = parts.filter(p => p.system === sys), k = spreadBy[sys]
        const lo = [0, 1, 2].map(i => Math.min(...set.map(p => p.c[i]))), hi = [0, 1, 2].map(i => Math.max(...set.map(p => p.c[i])))
        centre = lo.map((v, i) => (v + hi[i]) / 2)
        const reach = Math.max(...set.map(p => Math.hypot(p.c[0] - centre[0], p.c[1] - centre[1]) * (1 + k) + p.r * 0.6))
        target = Qt.vector3d(centre[0], centre[1], centre[2]); dist = Math.max(60, Math.min(330, reach * 2.9)); yaw = 0; pitch = 0
    }
    Keys.onPressed: e => {
        if (mode !== "Explore") {
            if (e.key >= Qt.Key_1 && e.key <= Qt.Key_4 && mode === "Name it") answer(options[e.key - Qt.Key_1])
            else if (e.key === Qt.Key_H) revealed = Math.min(3, revealed + 1)
            else if (e.key === Qt.Key_Space || e.key === Qt.Key_Return) ask()
            else return
            e.accepted = true
        }
    }

    // left rail
    Column {
        id: rail; x: 20; y: 18; width: 230; spacing: 12
        Txt { text: "Anatomy"; font.family: Theme.display; font.pixelSize: 40 }
        Seg { keys: ["Explore", "Name it", "Find it"]; value: root.mode; onPicked: k => { root.setMode(k); root.forceActiveFocus() } }
        Flow { width: parent.width; spacing: 6
            Repeater { model: Object.keys(root.names)
                Btn { required property string modelData; implicitHeight: 30; text: root.names[modelData]; active: root.layers[modelData]; dot: root.tones[modelData]
                    onHit: { const l = Object.assign({}, root.layers); l[modelData] = !l[modelData]; root.layers = l } } }
            Btn { implicitHeight: 30; text: "Skin"; active: root.skin; dot: root.tones.skin; onHit: root.skin = !root.skin }
            Btn { implicitHeight: 30; text: "Vital signs"; active: root.alive; dot: Theme.accent; visible: root.mode === "Explore"; onHit: root.alive = !root.alive }
        }
        Slide { width: parent.width; label: "Explode"; value: root.explode; onMoved: v => { root.explode = v; root.yaw = 0; root.pitch = 0; root.spin = false; root.sel = -1; root.home() }; visible: root.mode === "Explore" }
        Field { id: find; width: parent.width; hint: "Find a part"; visible: root.mode === "Explore"; input.font.pixelSize: 18 }
        List {
            id: list; width: parent.width; height: root.height - y - 36; visible: root.mode === "Explore"
            model: root.parts.map((p, i) => ({ p: p, i: i })).filter(o => o.p.system !== "skin" && root.layers[o.p.system] && o.p.name.toLowerCase().includes(find.text.toLowerCase()))
            currentIndex: -1
            delegate: Item { required property var modelData; width: list.width; height: 30
                Rectangle { x: 6; anchors.verticalCenter: parent.verticalCenter; width: 7; height: 7; radius: 4; color: root.tones[modelData.p.system] }
                Txt { x: 22; anchors.verticalCenter: parent.verticalCenter; text: modelData.p.name; color: root.sel === modelData.i ? Theme.accent : Theme.text }
                MouseArea { anchors.fill: parent; onClicked: root.choose(modelData.i) } }
        }
    }

    View3D {
        id: view
        x: 270; y: 0; width: parent.width - 270 - 330; height: parent.height
        environment: SceneEnvironment { backgroundMode: SceneEnvironment.Transparent; tonemapMode: SceneEnvironment.TonemapModeFilmic; aoStrength: 45; aoDistance: 4; aoSoftness: 30; antialiasingMode: SceneEnvironment.MSAA; antialiasingQuality: SceneEnvironment.High }
        Node {
            id: rig
            property real lift: 0
            position: Qt.vector3d(root.target.x, root.target.y + lift, root.target.z)
            eulerRotation: Qt.vector3d(root.pitch, root.yaw, 0)
            PerspectiveCamera { id: cam; z: root.dist * (1 + root.explode * 0.55); fieldOfView: 40; clipNear: 1; clipFar: 2000 }
            DirectionalLight { eulerRotation: Qt.vector3d(-38, -28, 0); brightness: 1.5; color: "#fff0dc"; ambientColor: "#454b4a" }
            DirectionalLight { eulerRotation: Qt.vector3d(-5, 58, 0); brightness: 0.55; color: "#9cc4c0" }
            DirectionalLight { eulerRotation: Qt.vector3d(-20, 165, 0); brightness: 0.9; color: "#ffd9b8" }
        }
        Repeater3D {
            model: root.parts
            Model {
                id: m
                required property var modelData
                required property int index
                readonly property bool isSkin: modelData.system === "skin"
                readonly property bool isGoal: root.goal === index && root.mode !== "Explore"
                readonly property bool hot: root.mode === "Explore" ? root.sel === index : (root.answered && isGoal) || (root.mode === "Name it" && isGoal)
                readonly property bool wrong: root.answered && root.picked === index && !isGoal
                // Find it shows the whole system as solid candidates so they can be clicked
                readonly property bool candidate: root.mode === "Find it" && root.goal >= 0 && modelData.system === root.parts[root.goal].system
                readonly property bool solid: hot || wrong || candidate || (root.mode === "Explore" && root.sel < 0 && !isSkin)
                readonly property color tone: wrong ? "#6f7674" : modelData.col
                // living body: the heart beats, the airways swell, the diaphragm drops
                readonly property real grow: !root.alive || root.mode !== "Explore" ? 1 : modelData.name === "Heart" ? 1 + 0.055 * root.beat : modelData.name.includes("bronchial") ? 1 + 0.03 * root.breath : 1
                readonly property real sink: root.alive && root.mode === "Explore" && (modelData.name === "Diaphragm" || modelData.name === "Liver" || modelData.name === "Spleen" || modelData.name === "Stomach") ? -1.1 * root.breath : 0
                scale: Qt.vector3d(grow, grow, grow)
                property real pulse: 0
                source: Sys.asset("anatomy/" + modelData.id + ".mesh")
                visible: isSkin ? root.skin : isGoal || wrong || (root.mode === "Find it" ? candidate : root.layers[modelData.system])
                pickable: !isSkin
                // exploding peels each system into its own lane, like a plate in an atlas
                property real spread: candidate ? root.spreadBy[modelData.system] : 0
                Behavior on spread { NumberAnimation { duration: 900; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }
                readonly property real lane: ({ bone: 0, muscle: -62, organ: 58, brain: 58, nerve: -116, artery: 112, vein: 150, skin: 0 })[modelData.system]
                position: Qt.vector3d(modelData.c[0] * (1 - grow) + root.explode * (lane + modelData.c[0] * 0.25) + spread * (modelData.c[0] - root.centre[0]),
                                      modelData.c[1] * (1 - grow) + sink + root.explode * ((modelData.c[1] - 85) * 0.12 + (modelData.system === "brain" ? 14 : 0)) + spread * (modelData.c[1] - root.centre[1]),
                                      modelData.c[2] * (1 - grow) + spread * (modelData.c[2] - root.centre[2]) * 0.3)
                materials: [ solid ? paint : ghost ]
                SequentialAnimation on pulse { running: m.hot; loops: Animation.Infinite; NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine } NumberAnimation { to: 0; duration: 700; easing.type: Easing.InOutSine } }
                CustomMaterial {
                    id: paint
                    property color tint: m.tone
                    property real kind: m.modelData.tex
                    property vector3d axis: Qt.vector3d(m.modelData.ax[0], m.modelData.ax[1], m.modelData.ax[2])
                    property color glowTint: root.answered && m.isGoal ? Theme.ok : "#ffe3a8"
                    property real glow: m.hot ? 0.15 + 0.4 * m.pulse : 0
                    shadingMode: CustomMaterial.Shaded
                    cullMode: Material.NoCulling
                    vertexShader: Sys.asset("shaders/tissue.vert")
                    fragmentShader: Sys.asset("shaders/tissue.frag")
                }
                CustomMaterial {
                    id: ghost
                    property color tint: m.isSkin ? (Theme.dark ? "#a9c9c0" : "#4f6a66") : m.modelData.col
                    property real strength: (m.isSkin ? 0.3 : root.mode === "Explore" && root.sel < 0 ? 0.55 : 0.32) * (Theme.dark ? 1 : 0.7)
                    shadingMode: CustomMaterial.Unshaded
                    sourceBlend: CustomMaterial.SrcAlpha
                    destinationBlend: Theme.dark ? CustomMaterial.One : CustomMaterial.OneMinusSrcAlpha
                    depthDrawMode: Material.NeverDepthDraw
                    cullMode: Material.NoCulling
                    vertexShader: Sys.asset("shaders/xray.vert")
                    fragmentShader: Sys.asset("shaders/xray.frag")
                }
            }
        }
    }
    MouseArea {
        anchors.fill: view
        property real px; property real py; property bool moved
        onPressed: e => { px = e.x; py = e.y; moved = false; root.spin = false; root.forceActiveFocus() }
        onPositionChanged: e => { if (Math.abs(e.x - px) + Math.abs(e.y - py) > 3) moved = true; root.yaw -= (e.x - px) * 0.4; root.pitch = Math.max(-70, Math.min(70, root.pitch - (e.y - py) * 0.3)); px = e.x; py = e.y }
        onWheel: w => root.dist = Math.max(30, Math.min(420, root.dist * (w.angleDelta.y > 0 ? 0.82 : 1.22)))
        onClicked: e => {
            if (moved) return
            const hit = view.pick(e.x, e.y).objectHit
            if (root.mode === "Explore") root.choose(hit ? hit.index : -1)
            else if (root.mode === "Find it" && hit && !root.answered) root.answer(hit.index)
        }
    }
    FrameAnimationLite { running: root.spin && root.visible; onTick: root.yaw += 0.12 }
    Txt { anchors.horizontalCenter: view.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 12; color: Theme.dim; font.pixelSize: 12; text: "Drag to turn, scroll to zoom, click a structure.  BodyParts3D © DBCLS, CC BY 4.0" }

    // right card
    Column {
        anchors.right: parent.right; anchors.rightMargin: 22; y: 24; width: 290; spacing: 12
        readonly property var part: root.mode === "Explore" ? (root.sel >= 0 ? root.parts[root.sel] : null) : (root.goal >= 0 ? root.parts[root.goal] : null)
        id: card
        Txt { visible: root.mode !== "Explore"; font.family: Theme.mono; font.pixelSize: 12; color: Theme.dim; text: "points " + root.score + "   asked " + root.asked + "   streak " + root.streak + "   best " + Sys.store.best }
        Txt {
            width: parent.width; wrapMode: Text.Wrap; font.family: Theme.display; font.pixelSize: 34
            text: root.mode === "Explore" ? (card.part ? card.part.name : "Pick a structure") : root.mode === "Name it" ? (root.answered ? card.part.name : "What is this?") : card.part ? "Find the " + card.part.name.toLowerCase() : ""
        }
        Txt { visible: card.part !== null && root.mode === "Explore"; text: card.part ? root.names[card.part.system] || "Skin" : ""; color: card.part ? root.tones[card.part.system] : Theme.dim }
        Txt { visible: root.mode === "Explore" && !card.part; width: parent.width; wrapMode: Text.Wrap; color: Theme.dim; text: root.parts.length + " structures from a real adult male reference body. Turn layers on and off, or explode it to see what hides behind what." }
        Canvas {
            id: strip; width: parent.width; height: 56
            visible: root.mode === "Explore" && root.alive && card.part !== null && card.part.name === "Heart"
            property real t: root.clock
            onTChanged: if (visible) requestPaint()
            onPaint: {
                const c = getContext("2d"); c.reset(); c.strokeStyle = Theme.accent; c.lineWidth = 1.6; c.beginPath()
                for (let x = 0; x < width; x++) {
                    const u = (((t - (width - x) / 130) % 0.833) + 0.833) % 0.833
                    const y = 38 - 26 * Math.exp(-Math.pow((u - 0.06) / 0.012, 2)) + 8 * Math.exp(-Math.pow((u - 0.095) / 0.012, 2)) - 5 * Math.exp(-Math.pow((u - 0.33) / 0.05, 2)) - 4 * Math.exp(-Math.pow((u - 0.76) / 0.03, 2))
                    x ? c.lineTo(x, y) : c.moveTo(x, y)
                }
                c.stroke()
            }
        }
        Repeater {
            model: card.part ? card.part.clues.filter(c => c).slice(0, root.mode === "Explore" || root.answered ? 3 : root.mode === "Find it" ? 0 : root.revealed) : []
            Txt { required property string modelData; width: card.width; wrapMode: Text.Wrap; text: modelData; lineHeight: 1.15
                NumberAnimation on opacity { from: 0; to: 1; duration: 500 }
                NumberAnimation on x { from: 24; to: 0; duration: 600; easing.type: Easing.OutExpo } }
        }
        Btn { visible: root.mode === "Name it" && !root.answered && root.revealed < 3; text: "Another clue (H)"; onHit: root.revealed++ }
        Repeater {
            model: root.mode === "Name it" ? root.options : []
            Btn { required property int modelData; required property int index; width: card.width; implicitHeight: 40
                text: (index + 1) + "   " + root.parts[modelData].name
                active: root.answered && (modelData === root.goal || modelData === root.picked); tone: modelData === root.goal ? Theme.ok : Theme.accent
                onHit: root.answer(modelData) }
        }
        Txt { visible: root.mode !== "Explore" && root.answered; width: parent.width; wrapMode: Text.Wrap; color: root.picked === root.goal ? Theme.ok : Theme.accent
            text: root.picked === root.goal ? "Correct." : root.picked >= 0 ? "You picked: " + root.parts[root.picked].name + ". This one will come back." : "" }
        Btn { visible: root.mode !== "Explore"; active: root.answered; text: root.answered ? "Next (space)" : "Skip"; onHit: { root.ask(); root.forceActiveFocus() } }
    }
}
