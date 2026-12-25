import QtQuick
import Quickshell.Services.Pipewire
import qs
import qs.bar

// The volume of one Pipewire node: drag, scroll or h/l to change, Enter to mute.
Line {
    id: root
    required property PwNode node
    readonly property real volume: node?.audio?.volume ?? 0
    readonly property bool muted: node?.audio?.muted ?? false

    function set(v) { if (node?.audio) node.audio.volume = Math.max(0, Math.min(1, v)); }
    onActivated: if (node?.audio) node.audio.muted = !muted
    onAdjusted: dir => set(volume + dir * 0.05)

    Item {
        width: Theme.ch(24)
        height: parent.height
        Meter {
            cells: 24
            value: root.volume
            color: root.muted ? Theme.c.overlay0 : Theme.c.accent
        }
        MouseArea {
            anchors.fill: parent
            onPressed: event => { root.list.current = root; root.set(event.x / width); }
            onPositionChanged: event => root.set(event.x / width)
        }
    }
    T {
        height: parent.height
        text: root.muted ? "  off" : `${Math.round(root.volume * 100)}%`.padStart(5)
        color: root.muted ? Theme.c.red : Theme.c.text
    }
}
