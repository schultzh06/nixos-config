import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.bar
import qs.services

// Flashes the volume when anything changes it: keys, the bar, an app or a new
// output. Clicks go through it.
PanelWindow {
    id: root

    property bool mic: false
    property bool armed: false // not for the values arriving at startup
    readonly property real volume: mic ? Audio.micVolume : Audio.volume
    readonly property bool muted: mic ? Audio.micMuted : Audio.muted

    function flash(isMic) {
        if (!armed || Ui.control) return;
        mic = isMic;
        visible = true;
        hide.restart();
    }

    visible: false
    screen: Ui.focusedScreen
    color: "transparent"
    anchors.bottom: true
    margins.bottom: Theme.barHeight + 40
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: box.implicitWidth
    implicitHeight: box.implicitHeight
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell"

    Connections {
        target: Audio
        function onVolumeChanged() { root.flash(false); }
        function onMutedChanged() { root.flash(false); }
        function onSinkChanged() { root.flash(false); }
        function onMicVolumeChanged() { root.flash(true); }
        function onMicMutedChanged() { root.flash(true); }
    }
    Timer { interval: 2000; running: true; onTriggered: root.armed = true }
    Timer { id: hide; interval: 1200; onTriggered: root.visible = false }

    Box {
        id: box
        title: root.mic ? "mic" : "volume"
        Row {
            height: Math.round(Theme.fontSize * 1.7)
            Meter {
                cells: 32
                value: root.volume
                color: root.muted ? Theme.c.overlay0 : root.mic ? Theme.c.teal : Theme.c.accent
            }
            T {
                height: parent.height
                text: root.muted ? "  off" : `${Math.round(root.volume * 100)}%`.padStart(5)
                color: root.muted ? Theme.c.red : Theme.c.text
            }
        }
        T {
            width: Theme.ch(37)
            elide: Text.ElideRight
            text: Audio.nodeName(root.mic ? Audio.source : Audio.sink)
            color: Theme.c.overlay1
        }
    }
}
