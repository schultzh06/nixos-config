import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.bar

// A titled box above the bar. The window covers the screen, so a click anywhere
// else closes it, and so does Escape. Other keys arrive through `key`.
PanelWindow {
    id: root

    property alias title: box.title
    property real center: 0 // where on the bar it belongs
    default property alias content: box.content
    signal dismissed
    signal key(var event)
    function takeKeys() { keys.forceActiveFocus(); } // back from a text field

    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    MouseArea {
        id: keys
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        focus: true
        onPressed: root.dismissed()
        Keys.onPressed: event => {
            event.accepted = true;
            if (event.key === Qt.Key_Escape) root.dismissed();
            else root.key(event);
        }
    }

    Box {
        id: box
        x: Math.round(Math.max(0, Math.min(root.width - width, root.center - width / 2)))
        y: root.height - Theme.barHeight - height - 4
        // clicks between the lines shouldn't close it
        MouseArea { parent: box; z: -1; anchors.fill: parent; acceptedButtons: Qt.AllButtons }
    }
}
