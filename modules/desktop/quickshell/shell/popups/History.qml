import QtQuick
import qs
import qs.bar
import qs.services

// Past notifications, newest on top. The selected one shows its text.
Popup {
    id: root

    readonly property int rows: 14
    property int selected: 0
    property int first: 0
    readonly property var picked: Notifs.list[selected] ?? null

    title: Notifs.dnd ? "notifications (dnd)" : "notifications"
    screen: Ui.focusedScreen
    center: width // against the right edge
    onDismissed: Notifs.history = false

    function select(i) {
        selected = Math.max(0, Math.min(Notifs.list.length - 1, i));
        first = Math.max(selected - rows + 1, Math.min(first, selected));
    }
    function when(time) {
        const d = new Date(time), pad = n => String(n).padStart(2, "0");
        if (d.toDateString() === new Date().toDateString()) return `${pad(d.getHours())}:${pad(d.getMinutes())}`;
        return ["sun", "mon", "tue", "wed", "thu", "fri", "sat"][d.getDay()] + String(d.getDate()).padStart(2);
    }

    onKey: event => {
        switch (event.key) {
        case Qt.Key_J: case Qt.Key_Down: select(selected + 1); break;
        case Qt.Key_K: case Qt.Key_Up: select(selected - 1); break;
        case Qt.Key_G: select(event.modifiers & Qt.ShiftModifier ? Notifs.list.length : 0); break;
        case Qt.Key_Return: case Qt.Key_Enter:
            if (picked) { Notifs.activate(picked); Notifs.history = false; }
            break;
        case Qt.Key_X: case Qt.Key_Delete: if (picked) { Notifs.remove(picked); select(selected); } break;
        case Qt.Key_C: Notifs.clear(); break;
        case Qt.Key_D: Notifs.dnd = !Notifs.dnd; break;
        case Qt.Key_Q: Notifs.history = false; break;
        }
    }

    Column {
        id: menu
        width: Theme.ch(64)

        T { visible: Notifs.list.length === 0; x: Theme.ch(2); text: "nothing here"; color: Theme.c.overlay0 }

        Repeater {
            model: Notifs.list.slice(root.first, root.first + root.rows)

            Rectangle {
                id: line
                required property var modelData
                required property int index
                readonly property int at: root.first + index
                readonly property bool chosen: at === root.selected
                width: menu.width
                height: chosen ? head.height + details.implicitHeight : head.height
                color: chosen ? Theme.c.surface0 : "transparent"

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onPositionChanged: root.selected = line.at
                    onClicked: event => {
                        const n = line.modelData;
                        if (event.button === Qt.RightButton) { Notifs.remove(n); return; }
                        Notifs.activate(n);
                        Notifs.history = false;
                    }
                    onWheel: event => root.select(root.selected + (event.angleDelta.y > 0 ? -1 : 1))
                }

                Item {
                    id: head
                    width: parent.width
                    height: Math.round(Theme.fontSize * 1.7)
                    T { x: Theme.ch(0.5); height: parent.height; visible: line.chosen; text: ">"; color: Theme.c.accent }
                    T { x: Theme.ch(2); height: parent.height; text: root.when(line.modelData.time); color: Theme.c.overlay0 }
                    T {
                        x: Theme.ch(8)
                        height: parent.height
                        width: Theme.ch(12)
                        elide: Text.ElideRight
                        text: line.modelData.app
                        color: line.modelData.critical ? Theme.c.red : Theme.label
                    }
                    T {
                        x: Theme.ch(21)
                        height: parent.height
                        width: parent.width - x - Theme.ch(1)
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: line.modelData.summary.replace(/\s+/g, " ")
                    }
                }
                Column {
                    id: details
                    visible: line.chosen
                    x: Theme.ch(21)
                    y: head.height
                    bottomPadding: line.modelData.body !== "" ? 5 : 0
                    T {
                        visible: text !== ""
                        width: menu.width - details.x - Theme.ch(1)
                        wrapMode: Text.Wrap
                        maximumLineCount: 8
                        elide: Text.ElideRight
                        color: Theme.c.subtext0
                        text: line.modelData.body
                    }
                }
            }
        }

        Rule { list: menu }
        T {
            x: Theme.ch(2)
            text: "⏎ open  x remove  c clear  d " + (Notifs.dnd ? "allow popups" : "do not disturb")
            color: Theme.c.overlay0
        }
    }
}
