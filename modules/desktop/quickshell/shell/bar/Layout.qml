import QtQuick
import Quickshell
import qs
import qs.services

// The layout's symbol, and mango's keymode when it isn't the normal one
Segment {
    id: root
    required property string monitor
    readonly property var info: Mango.monitor(monitor)
    readonly property string keymode: info?.keymode ?? "default"

    tipTitle: "layout"
    tip: () => info?.tags.find(t => t.is_active)?.layout ? "click to pick a layout" : ""
    onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/mango/layout-menu"])

    T { height: parent.height; text: `[${root.info?.layout_symbol ?? "?"}]`; color: Theme.label }
    T {
        height: parent.height
        visible: root.keymode !== "default"
        text: ` -- ${root.keymode.toUpperCase()} --`
        font.bold: true
        color: Theme.c.yellow
    }
}
