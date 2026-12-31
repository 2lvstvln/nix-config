import QtQuick
import Quickshell

FocusScope {
    id: root
    readonly property var panels: ["Anatomy", "Detective", "Morgue", "Bench", "Walls", "Colors", "Clip", "Keys", "Control"]
    function calc(e) {
        if (!/^[0-9+\-*\/().%^ ]+$/.test(e)) return ""
        try { const r = Function("return (" + e.replace(/\^/g, "**") + ")")(); return isFinite(r) ? String(Math.round(r * 1e10) / 1e10) : "" } catch (x) { return "" }
    }
    function results(q) {
        const low = q.toLowerCase()
        if (q.startsWith("=")) { const r = calc(q.slice(1)); return [{ label: r || "…", sub: "Enter copies the result", run: () => { if (r) Sys.copy(r) } }] }
        if (q.startsWith(">")) return [{ label: q.slice(1).trim() || "…", sub: "Run in a terminal", run: () => Sys.sh(["kitty", "--hold", "sh", "-c", q.slice(1)]) }]
        if (q.startsWith(":")) return panels.filter(p => p.toLowerCase().includes(low.slice(1))).map(p => ({ label: p, sub: "Open panel", keep: true, run: () => Sys.panel = p }))
        const uses = Sys.store.uses
        return [...DesktopEntries.applications.values]
            .filter(a => (a.name + " " + (a.genericName || "")).toLowerCase().includes(low))
            .sort((a, b) => (b.name.toLowerCase().startsWith(low) - a.name.toLowerCase().startsWith(low)) || (uses[b.name] || 0) - (uses[a.name] || 0) || a.name.localeCompare(b.name))
            .map(a => ({ label: a.name, sub: a.genericName || a.comment || "", icon: a.icon, run: () => { const u = Object.assign({}, Sys.store.uses); u[a.name] = (u[a.name] || 0) + 1; Sys.put("uses", u); a.execute() } }))
    }
    function go(i) { if (!i) return; i.run(); if (!i.keep) Sys.panel = "" }
    Field {
        id: q; x: 26; y: 16; width: parent.width - 52; focus: true; input.focus: true
        hint: "Search apps,  = math,  > command,  : panel"
        onTextChanged: list.currentIndex = 0
        onAccepted: root.go(list.model[list.currentIndex])
        input.Keys.onDownPressed: list.incrementCurrentIndex()
        input.Keys.onUpPressed: list.decrementCurrentIndex()
        input.Keys.onTabPressed: list.incrementCurrentIndex()
    }
    List {
        id: list
        x: 14; y: 80; width: parent.width - 28; height: parent.height - 92
        model: root.results(q.text)
        delegate: Item {
            required property var modelData
            required property int index
            width: list.width; height: 52
            Rectangle {
                id: ico; x: 16; anchors.verticalCenter: parent.verticalCenter; width: 32; height: 32; radius: 9; color: Theme.surface
                Txt { anchors.centerIn: parent; text: modelData.label.charAt(0).toUpperCase(); font.family: Theme.display; font.pixelSize: 20; color: Theme.accent; visible: img.status !== Image.Ready }
                Image { id: img; anchors.fill: parent; anchors.margins: 3; source: modelData.icon ? Quickshell.iconPath(modelData.icon, true) : ""; sourceSize: Qt.size(52, 52); asynchronous: true }
            }
            Txt { x: 62; y: modelData.sub ? 8 : 16; width: parent.width - 80; elide: Text.ElideRight; text: modelData.label; font.pixelSize: 17 }
            Txt { x: 62; y: 30; width: parent.width - 80; elide: Text.ElideRight; text: modelData.sub || ""; color: Theme.dim; font.pixelSize: 12 }
            MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: list.currentIndex = index; onClicked: root.go(modelData) }
        }
    }
}
