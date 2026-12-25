import QtQuick
import qs

// One line of a tray menu
Rectangle {
    id: root
    property alias text: label.text
    property bool active: true
    signal picked

    height: Math.round(Theme.fontSize * 1.6)
    color: active && area.containsMouse ? Theme.c.accent : "transparent"

    T {
        id: label
        height: parent.height
        color: !root.active ? Theme.c.overlay0 : area.containsMouse ? Theme.c.base : Theme.c.text
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: if (root.active) root.picked()
    }
}
