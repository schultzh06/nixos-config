import QtQuick
import qs

// ━━━━━─── a level between 0 and 1
Row {
    id: root
    property real value: 0
    property int cells: 5
    property color color: Theme.c.accent
    readonly property int filled: Math.round(Math.max(0, Math.min(1, value)) * cells)

    height: parent.height
    T { height: parent.height; text: "━".repeat(root.filled); color: root.color }
    T { height: parent.height; text: "━".repeat(root.cells - root.filled); color: Theme.c.surface1 }
}
