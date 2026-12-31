import QtQuick
// 1854 data as digitised from Snow's map (HistData package)
Column {
    id: lab
    property var file: null
    property int chosen: -1
    property int near: 0
    spacing: 8
    Txt { text: "Lab: the map. Click a ring to see which deaths are nearer to it than to any other pump."; color: Theme.dim }
    Rectangle {
        width: Math.min(lab.width, 640); height: width * 0.92; radius: 12; color: Theme.surface; clip: true
        Canvas {
            id: cv; anchors.fill: parent
            property int sel: lab.chosen
            property var f: lab.file
            onSelChanged: requestPaint()
            onFChanged: requestPaint()
            property color paper: Theme.surface
            onPaperChanged: requestPaint()
            function px(x) { return (x - 5) / 16 * width }
            function py(y) { return height - (y - 3) / 16.5 * height }
            function nearest(d, p) { let b = 0, best = 1e9; p.forEach((q, i) => { const v = Math.hypot(d[0] - q[1], d[1] - q[2]); if (v < best) { best = v; b = i } }); return b }
            onPaint: {
                const c = getContext("2d"); c.reset()
                if (!f || !f.map) return
                const m = f.map
                c.strokeStyle = Theme.line; c.lineWidth = 2
                m.streets.forEach(s => { c.beginPath(); s.forEach((p, i) => i ? c.lineTo(px(p[0]), py(p[1])) : c.moveTo(px(p[0]), py(p[1]))); c.stroke() })
                const seen = {}; let n = 0
                m.deaths.forEach(d => {
                    const k = d[0].toFixed(1) + "," + d[1].toFixed(1); seen[k] = (seen[k] || 0) + 1
                    const on = sel >= 0 && nearest(d, m.pumps) === sel; if (on) n++
                    c.fillStyle = on ? Theme.warm : Theme.accent
                    c.beginPath(); c.arc(px(d[0]), py(d[1]) - (seen[k] - 1) * 3, 2.2, 0, 7); c.fill()
                })
                m.pumps.forEach((p, i) => {
                    c.fillStyle = Theme.bg; c.strokeStyle = i === sel ? Theme.warm : Theme.cool; c.lineWidth = 2.5
                    c.beginPath(); c.arc(px(p[1]), py(p[2]), 10, 0, 7); c.fill(); c.stroke()
                    c.fillStyle = Theme.text; c.font = "bold 12px sans-serif"; c.textAlign = "center"; c.textBaseline = "middle"; c.fillText(p[0], px(p[1]), py(p[2]))
                })
                lab.near = n
            }
            MouseArea { anchors.fill: parent; onClicked: e => { if (!cv.f) return; lab.chosen = cv.f.map.pumps.findIndex(p => Math.hypot(cv.px(p[1]) - e.x, cv.py(p[2]) - e.y) < 16) } }
        }
    }
    Txt { font.family: Theme.mono; font.pixelSize: 13; text: lab.chosen >= 0 && lab.file.map ? "Pump " + lab.file.map.pumps[lab.chosen][0] + ": nearest pump for " + lab.near + " of " + lab.file.map.deaths.length + " deaths" : " " }
}
