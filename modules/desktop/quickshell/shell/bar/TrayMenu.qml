import QtQuick
import Quickshell
import qs
import qs.popups

// A tray app's menu, drawn as a TUI list. Submenus open in place.
Popup {
    id: root

    property var item: null
    property var path: [] // the submenus entered so far
    readonly property var handle: path.length > 0 ? path[path.length - 1] : item?.menu ?? null

    function open(where, trayItem) {
        path = [];
        item = trayItem;
        center = where.mapToItem(null, where.width / 2, 0).x;
        visible = true;
    }
    function close() { visible = false; }

    visible: false
    title: (item?.title || item?.id || "menu").toLowerCase()
    onDismissed: close()

    QsMenuOpener { id: opener; menu: root.handle }

    Column {
        id: list
        readonly property real widest: {
            let most = 16;
            for (const e of opener.children.values) most = Math.max(most, (e.text ?? "").length + 7);
            return Theme.ch(most);
        }

        TrayEntry {
            width: list.widest
            visible: root.path.length > 0
            text: " ‹ back"
            onPicked: root.path = root.path.slice(0, -1)
        }
        Repeater {
            model: opener.children
            Item {
                id: row
                required property var modelData
                width: list.widest
                height: modelData.isSeparator ? 9 : line.height
                Rectangle {
                    visible: row.modelData.isSeparator
                    y: 4
                    width: parent.width
                    height: 1
                    color: Theme.c.surface1
                }
                TrayEntry {
                    width: list.widest
                    id: line
                    visible: !row.modelData.isSeparator
                    active: row.modelData.enabled
                    text: {
                        const m = row.modelData;
                        const mark = m.buttonType === QsMenuButtonType.None ? "   "
                            : m.checkState === Qt.Checked ? "[x]" : "[ ]";
                        return `${mark} ${(m.text ?? "").replace(/_(?=\w)/, "")}${m.hasChildren ? " ›" : ""}`;
                    }
                    onPicked: {
                        if (row.modelData.hasChildren) {
                            root.path = [...root.path, row.modelData];
                        } else {
                            row.modelData.triggered();
                            root.close();
                        }
                    }
                }
            }
        }
    }
}
