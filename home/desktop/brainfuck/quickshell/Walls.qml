import QtQuick
import Quickshell.Io

FocusScope {
    id: root
    property string source: "Wallhaven"
    property string sorting: "toplist"
    property string range: "1M"
    property string ratio: ""
    property string atleast: "1920x1080"
    property string swatch: ""
    property var cats: [true, false, false]
    property var found: []
    property var local: []
    property int page: 0
    property int pages: 1
    property string seed: ""
    property string note: ""
    property bool busy: false
    property int serial: 0
    property var preview: null
    readonly property var shown: source === "Wallhaven" ? found : source === "Saved" ? Sys.store.favs : local

    function search(more) {
        if (more && (busy || page >= pages)) return
        const mine = ++serial, next = more ? page + 1 : 1
        busy = true; note = more ? "" : "Searching…"
        if (!more) { found = []; seed = "" }
        let u = "https://wallhaven.cc/api/v1/search?purity=100&page=" + next + "&sorting=" + sorting + "&categories=" + cats.map(c => c ? 1 : 0).join("")
        if (q.text) u += "&q=" + encodeURIComponent(q.text)
        if (sorting === "toplist") u += "&topRange=" + range
        if (ratio) u += "&ratios=" + ratio
        if (atleast) u += "&atleast=" + atleast
        if (swatch) u += "&colors=" + swatch
        if (seed) u += "&seed=" + seed
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== 4 || mine !== serial) return
            busy = false
            if (x.status !== 200) { note = x.status === 429 ? "Wallhaven rate limit reached. Wait a minute, then search again." : "Could not reach Wallhaven. Check your connection and search again."; return }
            const d = JSON.parse(x.responseText)
            found = more ? found.concat(d.data) : d.data
            page = d.meta.current_page; pages = d.meta.last_page; seed = d.meta.seed || ""
            note = found.length ? d.meta.total + " results" : "No matches. Remove a filter or try broader words."
        }
        x.open("GET", u); x.send()
    }
    function fileOf(w) { return Sys.home + "/Pictures/wallhaven/" + w.path.split("/").pop() }
    function get(w, apply) {
        if (w.local) { if (apply) Sys.setWall(w.local, ""); return }
        if (dl.running) { note = "Still downloading the previous one."; return }
        dl.apply = apply; dl.dest = fileOf(w); dl.ink = w.colors ? w.colors[w.colors.length > 2 ? 2 : 0] : ""
        dl.command = ["sh", "-c", 'test -s "$1" || { curl -fsSL --create-dirs -o "$1.part" "$2" && mv "$1.part" "$1"; }', "_", dl.dest, w.path]
        note = "Downloading " + w.resolution + "…"; dl.running = true
    }
    function faved(w) { return Sys.store.favs.some(f => f.id === w.id) }
    function fav(w) { Sys.put("favs", faved(w) ? Sys.store.favs.filter(f => f.id !== w.id) : [{ id: w.id, path: w.path, thumbs: w.thumbs, resolution: w.resolution, colors: w.colors, category: w.category, views: w.views, favorites: w.favorites }].concat(Sys.store.favs)) }

    Process { id: dl; property string dest; property string ink; property bool apply
        onExited: code => { if (code === 0) { if (apply) Sys.setWall(dest, ink); root.note = apply ? "Wallpaper set." : "Saved to Pictures/wallhaven." } else root.note = "Download failed. Try again." } }
    Process { id: scan; command: ["sh", "-c", "find \"$HOME/Pictures\" -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) | head -n 400"]
        stdout: StdioCollector { onStreamFinished: root.local = text.split("\n").filter(l => l).map(p => ({ local: p, id: p, resolution: p.split("/").pop(), thumbs: { large: "file://" + p }, path: "file://" + p })) } }
    Component.onCompleted: { search(false); scan.running = true }

    Field { id: q; x: 26; y: 14; width: 420; focus: true; input.focus: true; hint: "Search Wallhaven"; onAccepted: { root.source = "Wallhaven"; root.search(false) } }
    Seg { x: 470; y: 22; keys: ["Wallhaven", "Saved", "Library"]; value: root.source; onPicked: k => root.source = k }
    Flow {
        id: filters; x: 26; y: 76; width: parent.width - 52; spacing: 10; visible: root.source === "Wallhaven"
        Seg { keys: ["toplist", "relevance", "date_added", "views", "random"]; labels: ["Top", "Relevant", "Latest", "Viewed", "Random"]; value: root.sorting; onPicked: k => { root.sorting = k; root.search(false) } }
        Seg { visible: root.sorting === "toplist"; keys: ["1d", "1w", "1M", "6M", "1y"]; value: root.range; onPicked: k => { root.range = k; root.search(false) } }
        Seg { keys: ["", "16x9", "16x10", "21x9"]; labels: ["Any", "16:9", "16:10", "21:9"]; value: root.ratio; onPicked: k => { root.ratio = k; root.search(false) } }
        Seg { keys: ["1920x1080", "2560x1440", "3840x2160"]; labels: ["1080p", "1440p", "4K"]; value: root.atleast; onPicked: k => { root.atleast = k; root.search(false) } }
        Repeater { model: ["General", "Anime", "People"]
            Btn { required property string modelData; required property int index; text: modelData; active: root.cats[index]; dot: Theme.warm; onHit: { const c = root.cats.slice(); c[index] = !c[index]; if (c.some(v => v)) { root.cats = c; root.search(false) } } } }
    }
    Row {
        id: colours; x: 26; anchors.top: filters.bottom; anchors.topMargin: 8; spacing: 5; visible: filters.visible
        Repeater { model: ["660000", "cc0000", "ea4c88", "663399", "0066cc", "0099cc", "66cccc", "336600", "77cc33", "999900", "ffcc33", "ff6600", "663300", "000000", "999999", "ffffff", "424153"]
            Rectangle { required property string modelData; readonly property bool on: root.swatch === modelData; width: on ? 38 : 22; height: 18; radius: 9; color: "#" + modelData; border.color: on ? Theme.text : Theme.line; border.width: on ? 2 : 1
                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutBack } }
                MouseArea { anchors.fill: parent; onClicked: { root.swatch = parent.on ? "" : parent.modelData; root.search(false) } } } }
    }
    Row { x: colours.visible ? colours.x + colours.width + 20 : 26; y: colours.visible ? colours.y - 3 : 78; spacing: 6
        Repeater { model: colours.visible ? ["anatomy", "deep sea", "circuit", "microscope", "noir city"] : []
            Btn { required property string modelData; implicitHeight: 24; text: modelData; onHit: { q.text = modelData; root.sorting = "relevance"; root.search(false) } } }
    }
    GridView {
        id: grid
        x: 20; y: root.source === "Wallhaven" ? colours.y + 36 : 78
        width: parent.width - 40; height: parent.height - y - 36
        clip: true; cellWidth: width / 4; cellHeight: cellWidth * 0.64
        model: root.shown
        cacheBuffer: 200
        onContentYChanged: if (root.source === "Wallhaven" && contentY + height > contentHeight - cellHeight && root.found.length) root.search(true)
        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            width: grid.cellWidth; height: grid.cellHeight
            Rectangle {
                anchors.fill: parent; anchors.margins: 6; radius: 10; clip: true
                color: cell.modelData.colors ? cell.modelData.colors[0] : Theme.surface
                scale: h.containsMouse ? 1.035 : 1; z: h.containsMouse ? 2 : 0
                Behavior on scale { NumberAnimation { duration: 420; easing.type: Easing.OutExpo } }
                Image { anchors.fill: parent; source: cell.modelData.thumbs.large; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 420
                    opacity: status === Image.Ready ? 1 : 0; scale: h.containsMouse ? 1.08 : 1
                    Behavior on opacity { NumberAnimation { duration: 500 } } Behavior on scale { NumberAnimation { duration: 1600; easing.type: Easing.OutCubic } } }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 28; color: "#b0000000"; opacity: h.containsMouse ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 200 } }
                    Txt { x: 10; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 20; elide: Text.ElideMiddle; text: cell.modelData.resolution; font.pixelSize: 12; color: "#fff" } }
                MouseArea { id: h; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: e => { if (e.button === Qt.RightButton) root.get(cell.modelData, true); else root.preview = cell.modelData } }
            }
        }
    }
    Txt { x: 26; anchors.bottom: parent.bottom; anchors.bottomMargin: 10; color: Theme.dim; font.pixelSize: 13
        text: root.source === "Wallhaven" ? (root.busy ? "Loading… " : "") + root.note + (root.found.length ? ".  Click to preview, right click to set." : "") : root.shown.length ? root.shown.length + " images" : root.source === "Saved" ? "Nothing saved yet. Open a wallpaper and press Favourite." : "No images found in your Pictures folder." }

    Rectangle {
        id: pv
        anchors.fill: parent; color: Theme.bg
        opacity: root.preview ? 1 : 0; visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 300 } }
        property var w: null
        Connections { target: root; function onPreviewChanged() { if (root.preview) pv.w = root.preview } }
        MouseArea { anchors.fill: parent }
        Image { id: low; x: 24; y: 24; width: parent.width - 48; height: parent.height - 110; fillMode: Image.PreserveAspectFit; source: pv.w ? pv.w.thumbs.large : ""; asynchronous: true
            scale: root.preview ? 1 : 0.92; Behavior on scale { NumberAnimation { duration: 600; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } } }
        Image { anchors.fill: low; scale: low.scale; fillMode: Image.PreserveAspectFit; source: pv.w && root.preview ? pv.w.path : ""; asynchronous: true; sourceSize.width: 1600; opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 400 } } }
        Row { x: 24; anchors.bottom: parent.bottom; anchors.bottomMargin: 22; spacing: 8
            Btn { text: "Back"; onHit: root.preview = null }
            Btn { text: "Set wallpaper"; active: true; onHit: root.get(pv.w, true) }
            Btn { text: "Download"; visible: pv.w !== null && !pv.w.local; onHit: root.get(pv.w, false) }
            Btn { text: pv.w && root.faved(pv.w) ? "Unfavourite" : "Favourite"; visible: pv.w !== null && !pv.w.local; onHit: root.fav(pv.w) }
            Repeater { model: pv.w && pv.w.colors ? pv.w.colors : []
                Rectangle { required property string modelData; width: 28; height: 28; radius: 14; color: modelData; anchors.verticalCenter: parent.verticalCenter; border.color: Theme.line
                    MouseArea { anchors.fill: parent; onClicked: Sys.copy(parent.modelData) } } }
            Txt { anchors.verticalCenter: parent.verticalCenter; leftPadding: 12; color: Theme.dim; font.pixelSize: 13
                text: pv.w ? pv.w.resolution + (pv.w.views !== undefined ? ",  " + pv.w.views + " views, " + pv.w.favorites + " favourites" : "") + "   " + root.note : "" }
        }
    }
}
