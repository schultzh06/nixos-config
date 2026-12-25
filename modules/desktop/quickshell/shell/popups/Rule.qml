import QtQuick
import qs

// ──────
Item {
    required property Item list
    width: list.width
    height: 11
    Rectangle { y: 5; width: parent.width; height: 1; color: Theme.c.surface1 }
}
