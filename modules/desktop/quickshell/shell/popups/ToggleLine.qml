import QtQuick
import qs
import qs.bar

// [x] with a word on its state
Line {
    id: root
    property bool on: false
    property string note: on ? "on" : "off"
    property string mark: "[x]"
    property string unmark: "[ ]"

    T { height: parent.height; text: root.on ? root.mark : root.unmark; color: root.on ? Theme.c.accent : Theme.c.overlay0 }
    T {
        height: parent.height
        width: Math.min(implicitWidth, Theme.ch(39 - root.indent - root.labelCells))
        elide: Text.ElideRight
        text: " " + root.note
        color: root.on ? Theme.c.text : Theme.c.overlay0
    }
}
