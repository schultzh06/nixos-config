import QtQuick
import qs

// ──────, gone while the list is filtered
Item {
    required property Item list
    width: list.width
    height: 11
    visible: !list.query
    Rectangle { y: 5; width: parent.width; height: 1; color: Theme.c.surface1 }
}
