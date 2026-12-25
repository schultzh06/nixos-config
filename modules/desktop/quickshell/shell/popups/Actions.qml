import QtQuick
import qs
import qs.bar
import qs.services

// [reply] [mark as read]
Flow {
    id: root
    required property var n
    width: Theme.ch(44)
    visible: n.actions.length > 0
    topPadding: 4

    Repeater {
        model: root.n.actions
        T {
            required property var modelData
            text: `[${modelData.text.toLowerCase()}] `
            color: area.containsMouse ? Theme.c.accent : Theme.label
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                onClicked: { const n = root.n; modelData.invoke(); Notifs.remove(n); }
            }
        }
    }
}
