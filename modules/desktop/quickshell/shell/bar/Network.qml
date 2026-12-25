import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services

// Connection and speed. Click for nmtui.
Segment {
    id: root
    property string addresses: ""

    tipTitle: "network"
    tip: () => (addresses || "…") + (Stats.wifi ? `\nsignal ${Stats.wifiSignal}%` : "")
    onHoveredChanged: if (hovered) ip.running = true
    onClicked: Ui.launch(["kitty", "--class", "kitty-float", "-e", "nmtui"])

    Process {
        id: ip
        command: ["ip", "-br", "-4", "addr", "show", "up"]
        stdout: StdioCollector {
            onStreamFinished: root.addresses = text.trim().split("\n")
                .map(l => l.trim().split(/\s+/)).filter(f => f[0] !== "lo" && f[2])
                .map(f => `${f[0].padEnd(12)} ${f[2]}`).join("\n")
        }
    }

    T {
        height: parent.height
        text: Stats.iface === "" ? "offline" : Stats.wifi ? `wifi ${Stats.wifiSignal}%` : "eth"
        color: Stats.iface === "" ? Theme.c.red : Theme.label
    }
    T { height: parent.height; visible: Stats.iface !== ""; text: " ↓"; color: Theme.c.green }
    T { height: parent.height; visible: Stats.iface !== ""; text: Stats.human(Stats.down).padStart(5) }
    T { height: parent.height; visible: Stats.iface !== ""; text: " ↑"; color: Theme.c.peach }
    T { height: parent.height; visible: Stats.iface !== ""; text: Stats.human(Stats.up).padStart(5) }
}
