import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

// The tooltip above the bar. It has the whole screen to place its box in, since
// mango only blurs behind windows like this one and not behind real popups.
// Clicks go through it.
PanelWindow {
    id: root

    property Item target: null
    readonly property string body: target?.tip ? target.tip() : ""

    visible: target !== null && body !== ""
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell"

    Box {
        x: {
            if (!root.target) return 0;
            const middle = root.target.mapToItem(null, root.target.width / 2, 0).x;
            return Math.round(Math.max(0, Math.min(root.width - width, middle - width / 2)));
        }
        y: root.height - Theme.barHeight - height - 4
        title: root.target?.tipTitle ?? ""
        T {
            text: root.body
            lineHeight: 1.15
        }
    }
}
