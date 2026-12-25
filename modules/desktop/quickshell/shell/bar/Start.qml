import QtQuick
import Quickshell
import qs
import qs.services

// The NixOS button
Segment {
    id: root
    divider: false
    pad: 1.5
    color: hovered ? Theme.c.accent : "transparent"
    tipTitle: "nixos"
    tip: () => "left    run\nmiddle  control center\nright   power"

    onClicked: Ui.openPrompt({ title: "run" })
    onMiddleClicked: Ui.control = true
    onRightClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/mango/power-menu"])

    T {
        height: parent.height
        text: "\uf313"
        font.pixelSize: Theme.fontSize + 4
        color: root.hovered ? Theme.c.base : Theme.c.accent
    }
}
