import QtQuick
import qs

// ┌─ title ───┐ around its content. As see-through as the bar; mango blurs what
// is behind it. The border is drawn in pieces to leave a gap for the title.
Item {
    id: root

    property string title: ""
    default property alias content: inner.data
    readonly property int edge: Math.round(Theme.fontSize * 0.7) // where the border is
    readonly property int gapStart: title === "" ? 0 : Theme.ch(1.5)
    readonly property int gapEnd: title === "" ? 0 : gapStart + Math.ceil(label.implicitWidth) + Theme.ch(1.5)

    implicitWidth: Math.ceil(Math.max(inner.implicitWidth + 2 * Theme.ch(1.5), label.implicitWidth + Theme.ch(5)))
    implicitHeight: Math.ceil(inner.implicitHeight + edge + Theme.fontSize + 8)

    readonly property color fill: Theme.alpha(Theme.c.base, Theme.opacity)
    property color line: Theme.c.accent

    // the box, and the half of the title that sticks out of it
    Rectangle { color: root.fill; y: root.edge; width: root.width; height: root.height - root.edge }
    Rectangle { color: root.fill; x: root.gapStart; width: root.gapEnd - root.gapStart; height: root.edge }

    Rectangle { color: root.line; y: root.edge; width: root.gapStart; height: 1 }
    Rectangle { color: root.line; x: root.gapEnd; y: root.edge; width: root.width - root.gapEnd; height: 1 }
    Rectangle { color: root.line; y: root.edge; width: 1; height: root.height - root.edge }
    Rectangle { color: root.line; x: root.width - 1; y: root.edge; width: 1; height: root.height - root.edge }
    Rectangle { color: root.line; y: root.height - 1; width: root.width; height: 1 }

    T {
        id: label
        x: root.gapStart + Theme.ch(0.75)
        y: Math.round(root.edge - height / 2)
        text: root.title
        color: root.line
    }

    Column {
        id: inner
        x: Theme.ch(1.5)
        y: root.edge + Theme.fontSize * 0.5 + 4
    }
}
