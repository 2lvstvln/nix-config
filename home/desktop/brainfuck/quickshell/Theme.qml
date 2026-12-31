pragma Singleton
import QtQuick
import Quickshell

// Colour follows the anatomy-atlas convention: arterial = act, venous = inform, nerve = focus.
Singleton {
    id: t
    // generated in OKLCH: tinted neutrals (60), text ramp (30), one accent (10); all text pairs pass WCAG AA
    readonly property var all: ({
        theatre: { label: "Theatre", bg: "#05110f", surface: "#0d1b19", raised: "#192926", line: "#2c3d3a", text: "#efe9db", dim: "#96aca7", accent: "#e56451", cool: "#7bb9af", warm: "#e3be7a", ok: "#7fc396", dark: true, living: 3 },
        formalin: { label: "Formalin", bg: "#140d05", surface: "#1f160d", raised: "#2d2318", line: "#42372b", text: "#efe9db", dim: "#afa594", accent: "#e5a151", cool: "#7cafb7", warm: "#ddca8d", ok: "#96be8d", dark: true, living: 0 },
        nocturne: { label: "Nocturne", bg: "#080e1a", surface: "#111826", raised: "#1d2536", line: "#30394c", text: "#efe9db", dim: "#9ea6b6", accent: "#e97871", cool: "#7ea7dc", warm: "#e1c486", ok: "#82c9a9", dark: true, living: 1 },
        folio: { label: "Folio", bg: "#e9e2d4", surface: "#f3eee2", raised: "#ded5c2", line: "#bfb59f", text: "#281e17", dim: "#615448", accent: "#ad2f21", cool: "#295a7a", warm: "#835a17", ok: "#276340", dark: false, living: 2 }
    })
    readonly property var p: all[Sys.store.theme] || all.theatre
    readonly property bool dark: p.dark
    property color bg: p.bg
    property color surface: p.surface
    property color raised: p.raised
    property color line: p.line
    property color text: p.text
    property color dim: p.dim
    property color accent: (Sys.store.accent && Sys.store.wallInk) ? Sys.store.wallInk : p.accent
    property color cool: p.cool
    property color warm: p.warm
    property color ok: p.ok
    Behavior on bg { ColorAnimation { duration: 700 } }
    Behavior on surface { ColorAnimation { duration: 700 } }
    Behavior on raised { ColorAnimation { duration: 700 } }
    Behavior on line { ColorAnimation { duration: 700 } }
    Behavior on text { ColorAnimation { duration: 700 } }
    Behavior on dim { ColorAnimation { duration: 700 } }
    Behavior on accent { ColorAnimation { duration: 700 } }
    Behavior on cool { ColorAnimation { duration: 700 } }

    readonly property string display: "EB Garamond"
    readonly property string ui: "IBM Plex Sans Condensed"
    readonly property string mono: "IBM Plex Mono"
    // emphasized decelerate: fast leave, long soft landing
    readonly property var ease: [0.05, 0.7, 0.1, 1.0, 1, 1]
    function a(c, o) { return Qt.rgba(c.r, c.g, c.b, o) }
}
