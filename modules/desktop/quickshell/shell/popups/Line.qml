import QtQuick
import qs
import qs.bar
import "../services/Match.js" as Match

// A selectable line of a popup: "> label   content". `list` is the item that
// holds the selection, in a property called `current`, and the filter, in `query`.
// Hide a line with `available`, since the filter uses `visible`.
Rectangle {
    id: root

    required property Item list
    property string label: ""
    property int labelCells: 12
    property int indent: 0
    property bool available: true
    property string terms: label // what the filter looks at
    property string more: "" // other words that find it, ranked lower
    readonly property real score: !list.query ? 1
        : Math.max(Match.score(list.query, terms, true), Match.score(list.query, more, false) * 0.4)
    readonly property bool selectable: true
    readonly property bool selected: list.current === root
    default property alias content: row.data

    signal activated // Enter or click
    signal adjusted(int dir) // h/l, arrows or the wheel: -1 or 1
    signal opened // o or right click

    visible: available && score > 0
    width: list.width
    height: Math.round(Theme.fontSize * 1.7)
    color: selected ? Theme.c.surface0 : "transparent"

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        // Only a real move selects, so opening under the pointer doesn't.
        onPositionChanged: root.list.current = root
        onClicked: event => {
            root.list.current = root;
            if (event.button === Qt.RightButton) root.opened();
            else root.activated();
        }
        onWheel: event => root.adjusted(event.angleDelta.y > 0 ? 1 : -1)
    }

    T {
        x: Theme.ch(0.5)
        height: parent.height
        visible: root.selected
        text: ">"
        color: Theme.c.accent
    }
    T {
        x: Theme.ch(2 + root.indent)
        height: parent.height
        width: Theme.ch(root.labelCells - 1)
        elide: Text.ElideRight
        text: root.label
        color: root.selected ? Theme.c.text : Theme.c.subtext0
    }
    Row {
        id: row
        x: Theme.ch(2 + root.indent + root.labelCells)
        height: parent.height
    }
}
