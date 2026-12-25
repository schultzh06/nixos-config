import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

// Notifications popping up in the top right corner, newest on top. Below
// fullscreen windows, so games and videos stay undisturbed.
PanelWindow {
    id: root

    visible: Notifs.popups.length > 0
    screen: Ui.focusedScreen
    color: "transparent"
    anchors { top: true; right: true }
    margins { top: 10; right: 10 }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: Math.max(1, column.implicitWidth)
    implicitHeight: Math.max(1, column.implicitHeight)
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "shell"

    Column {
        id: column
        spacing: 6
        Repeater {
            model: Notifs.popups.slice(0, 5)
            Toast {}
        }
    }
}
