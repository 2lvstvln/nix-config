import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris

ShellRoot {
    id: shell
    property bool booted: false
    readonly property var focused: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name) || Quickshell.screens[0]

    NotificationServer {
        id: server
        bodySupported: true
        keepOnReload: true
        onNotification: n => { n.tracked = true; if (!Sys.dnd) Sys.toast(n.summary, n.body) }
    }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    Binding { target: Sys; property: "notifs"; value: server.trackedNotifications.values.slice().reverse() }
    Binding { target: Sys; property: "sink"; value: Pipewire.defaultAudioSink }
    Binding { target: Sys; property: "player"; value: Mpris.players.values.find(p => p.isPlaying) || Mpris.players.values[0] || null }
    Connections {
        target: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
        function onVolumeChanged() { Sys.osd("Volume", Pipewire.defaultAudioSink.audio.volume) }
        function onMutedChanged() { Sys.osd(Pipewire.defaultAudioSink.audio.muted ? "Muted" : "Volume", Pipewire.defaultAudioSink.audio.muted ? 0 : Pipewire.defaultAudioSink.audio.volume) }
    }
    Process { id: bright; command: ["sh", "-c", "brightnessctl -m | cut -d, -f4 | tr -d %"]; stdout: StdioCollector { onStreamFinished: if (text.trim()) Sys.osd("Brightness", Number(text) / 100) } }
    IpcHandler {
        target: "shell"
        function toggle(panel: string): void { Sys.toggle(panel) }
        function pick(): void { Sys.pick() }
        function brightness(): void { bright.running = true }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "brainfuck-backdrop"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            Backdrop { anchors.fill: parent }
        }
    }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: top
            required property var modelData
            screen: modelData
            WlrLayershell.namespace: "brainfuck-bar"
            anchors { top: true; left: true; right: true }
            implicitHeight: 42
            Bar {
                anchors.fill: parent
                workspace: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
                occupied: Hyprland.workspaces.values.map(w => w.id)
                onGo: n => Sys.sh(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + n + " })"])
            }
        }
    }
    PanelWindow {
        screen: shell.focused
        visible: Sys.panel !== "" || stage.current !== ""
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "brainfuck-stage"
        WlrLayershell.keyboardFocus: Sys.panel !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        Stage { id: stage; anchors.fill: parent }
    }
    PanelWindow {
        screen: shell.focused
        visible: toasts.count > 0
        WlrLayershell.layer: WlrLayer.Overlay
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; right: true }
        margins { top: 52; right: 12 }
        implicitWidth: 340; implicitHeight: 460
        color: "transparent"
        mask: Region { item: toasts.column }
        Toasts { id: toasts; anchors.fill: parent }
    }
    PanelWindow {
        screen: shell.focused
        WlrLayershell.layer: WlrLayer.Overlay
        exclusionMode: ExclusionMode.Ignore
        anchors { bottom: true }
        margins { bottom: 48 }
        implicitWidth: 320; implicitHeight: 62
        color: "transparent"
        mask: Region {}
        Osd { anchors.fill: parent }
    }
    LazyLoader {
        active: !shell.booted
        PanelWindow {
            screen: shell.focused
            WlrLayershell.layer: WlrLayer.Overlay
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            Boot { anchors.fill: parent; onFinished: shell.booted = true }
        }
    }
}
