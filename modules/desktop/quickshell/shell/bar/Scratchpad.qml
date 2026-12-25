import QtQuick
import qs
import qs.services

// [S], or the name of the scratchpad that is open. Click to pick one or hide it.
Segment {
    id: root
    required property string monitor
    readonly property var open: Scratch.openOn(monitor)

    tipTitle: "scratchpads"
    tip: () => Scratch.list.map(s => `${s.name.padEnd(10)} ${Scratch.windowOf(s) ? "running" : "-"}`).join("\n")
    onClicked: Scratch.toggle(monitor)

    T {
        height: parent.height
        text: `[${root.open ? Scratch.nameOf(root.open) : "S"}]`
        font.bold: root.open !== null
        color: root.open ? Theme.c.accent : Theme.label
    }
}
