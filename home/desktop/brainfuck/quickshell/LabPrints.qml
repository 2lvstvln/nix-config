import QtQuick
// schematic training prints: same loop pattern, different minutiae
Column {
    id: lab
    property var file: null
    spacing: 10
    function draw(c, w, h, seed, ink, noisy) {
        let s = seed
        const rnd = () => { s = (s * 48271) % 2147483647; return s / 2147483647 }
        const marks = []
        for (let i = 0; i < 16; i++) marks.push({ r: 2 + Math.floor(rnd() * 9), a: Math.PI * (0.75 + rnd() * 1.5), fork: rnd() > 0.5 })
        c.strokeStyle = ink; c.lineWidth = w / 75; c.lineCap = "round"
        const cx = w / 2, cy = h * 0.55, gap = w / 27
        const at = (r, a) => ({ x: cx + Math.cos(a) * (r * gap) * (1 + 0.04 * Math.sin(a * 3 + r)), y: cy + Math.sin(a) * (r * gap) * 1.18 })
        for (let r = 1; r < 13; r++) {
            let down = true
            for (let a = Math.PI * 0.6; a < Math.PI * 2.4; a += 0.04) {
                const cut = marks.some(m => !m.fork && m.r === r && Math.abs(m.a - a) < 0.55 / r)
                const p = at(r, a)
                if (cut) { if (!down) c.stroke(); down = true; continue }
                if (down) { c.beginPath(); c.moveTo(p.x, p.y); down = false } else c.lineTo(p.x, p.y)
            }
            if (!down) c.stroke()
        }
        marks.filter(m => m.fork).forEach(m => { c.beginPath(); const a = at(m.r, m.a), b = at(m.r + 0.55, m.a + 1.1 / m.r), d = at(m.r + 1, m.a + 2 / m.r); c.moveTo(a.x, a.y); c.quadraticCurveTo(b.x, b.y, d.x, d.y); c.stroke() })
        if (noisy) { c.fillStyle = Theme.surface; for (let i = 0; i < 70; i++) { c.globalAlpha = 0.35 + rnd() * 0.5; c.beginPath(); c.arc(rnd() * w, rnd() * h, 2 + rnd() * 9, 0, 7); c.fill() } c.globalAlpha = 1 }
    }
    Txt { text: "Lab: the latent mark (top left) and three inked cards. Count forks and breaks."; color: Theme.dim }
    Row {
        spacing: 10
        Repeater {
            model: [[7231, "Latent mark"], [1187, "Card 1"], [7231, "Card 2"], [5099, "Card 3"]]
            Column {
                required property var modelData
                required property int index
                spacing: 4
                Rectangle {
                    width: Math.min(230, (lab.width - 30) / 4); height: width * 1.25; radius: 10; color: Theme.surface; border.color: index === 0 ? Theme.accent : Theme.line; clip: true
                    Canvas { anchors.fill: parent; anchors.margins: 8; rotation: index === 0 ? 29 : 0; scale: z.containsMouse ? 1.7 : 1
                        transformOrigin: Item.Center
                        Behavior on scale { NumberAnimation { duration: 380; easing.type: Easing.OutExpo } }
                        property color paper: Theme.surface
                        onPaperChanged: requestPaint()
                        onPaint: { const c = getContext("2d"); c.reset(); lab.draw(c, width, height, modelData[0], index === 0 ? Theme.accent : Theme.text, index === 0) } }
                    MouseArea { id: z; anchors.fill: parent; hoverEnabled: true }
                }
                Txt { text: modelData[1]; font.pixelSize: 13 }
            }
        }
    }
}
