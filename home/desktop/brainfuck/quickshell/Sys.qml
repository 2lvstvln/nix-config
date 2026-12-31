pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: s
    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: home + "/.local/state/brainfuck"
    property string panel: ""
    property var store: ({ theme: "theatre", wall: "", wallInk: "", accent: false, living: true, inks: [], favs: [], uses: {}, cases: {}, missed: {}, best: 0 })

    property real cpu: 0
    property real mem: 0
    property int bat: -1
    property bool charging: false
    property int temp: 0
    property var cpuHist: []
    property var last: [0, 0]
    // filled by shell.qml from PipeWire, MPRIS and the notification server
    property var sink: null
    property var player: null
    property var notifs: []
    property bool dnd: false

    signal toast(string title, string body)
    signal osd(string label, real value)

    // real file paths: Qt Quick 3D and shaders cannot read Quickshell's virtual config URLs
    function asset(p) { return "file://" + Quickshell.shellPath(p) }
    function toggle(p) { panel = panel === p ? "" : p }
    function sh(a) { Quickshell.execDetached(a) }
    function copy(t) { sh(["sh", "-c", 'printf %s "$1" | wl-copy', "_", t]); toast("Copied", t) }
    function put(k, v) { const n = Object.assign({}, store); n[k] = v; store = n; state.setText(JSON.stringify(n)) }
    function pick() { panel = ""; pickDelay.restart() }
    function setWall(path, ink) { put("wallInk", ink || ""); put("wall", path) }

    Component.onCompleted: {
        sh(["mkdir", "-p", dir, home + "/Pictures/wallhaven"])
        try { const d = JSON.parse(state.text()); store = Object.assign({}, store, d) } catch (e) {}
    }
    FileView { id: state; path: s.dir + "/state.json"; blockLoading: true; printErrors: false }
    Timer { id: pickDelay; interval: 450; onTriggered: picker.running = true }
    Process {
        id: picker
        command: ["hyprpicker", "-a"]
        stdout: StdioCollector {
            onStreamFinished: {
                const c = text.trim()
                if (!c) return
                s.put("inks", [c].concat(s.store.inks.filter(i => i !== c)).slice(0, 24))
                s.panel = "Colors"
            }
        }
    }
    Process {
        id: vitals
        command: ["sh", "-c", "head -n1 /proc/stat; awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{print 1-a/t}' /proc/meminfo; cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1 || true; echo; cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -n1; echo; cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.split("\n").filter(x => x !== "")
                if (l.length < 2) return
                const v = l[0].trim().split(/\s+/).slice(1, 9).map(Number)
                const total = v.reduce((a, b) => a + b, 0), idle = v[3] + v[4]
                if (total > s.last[0]) s.cpu = 1 - (idle - s.last[1]) / (total - s.last[0])
                s.last = [total, idle]
                s.mem = Number(l[1])
                if (l.length > 3) { s.bat = Number(l[2]); s.charging = l[3] === "Charging" }
                if (l.length > 4) s.temp = Math.round(Number(l[l.length - 1]) / 1000)
                s.cpuHist = s.cpuHist.concat(s.cpu).slice(-80)
            }
        }
    }
    Timer { interval: 2000; running: true; repeat: true; triggeredOnStart: true; onTriggered: vitals.running = true }
}
