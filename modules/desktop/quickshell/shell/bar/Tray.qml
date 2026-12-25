import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs

Segment {
    id: root
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        Item {
            id: entry
            required property SystemTrayItem modelData
            // Segment's own mouse area is on top, so clicks are handled there.
            width: Theme.ch(3)
            height: parent.height
            Image {
                anchors.centerIn: parent
                width: 16
                height: 16
                sourceSize: Qt.size(32, 32)
                source: entry.modelData.icon
            }
        }
    }

    function at(x) {
        const i = Math.floor((x - Theme.ch(pad)) / Theme.ch(3));
        return SystemTray.items.values[Math.max(0, Math.min(i, SystemTray.items.values.length - 1))];
    }

    MouseArea {
        parent: root
        z: 1
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: event => {
            const item = root.at(event.x);
            if (!item) return;
            const menu = event.button === Qt.RightButton || item.onlyMenu;
            if (menu && item.hasMenu) root.bar.toggleMenu(root, item);
            else if (event.button === Qt.MiddleButton) item.secondaryActivate();
            else item.activate();
        }
    }
}
