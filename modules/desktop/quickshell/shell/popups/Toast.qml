import QtQuick
import qs
import qs.bar
import qs.services

// One popup. Left click opens it, right click puts it away, middle click all.
// Pointing at it stops the clock.
Box {
    id: root
    required property var modelData
    readonly property var n: modelData
    readonly property int textCells: 44 - (picture.visible ? 7 : 0)

    title: n.app
    line: n.critical ? Theme.c.red : n.urgency === 0 ? Theme.c.overlay0 : Theme.c.accent

    HoverHandler { onHoveredChanged: root.n.held = hovered }
    MouseArea {
        parent: root
        z: -1
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: event => {
            if (event.button === Qt.LeftButton) Notifs.activate(root.n);
            else if (event.button === Qt.RightButton) root.n.shown = false;
            else Notifs.hidePopups();
        }
    }

    Row {
        spacing: Theme.ch(1)
        Image {
            id: picture
            visible: root.n.image !== "" && status !== Image.Error
            width: Theme.ch(6)
            height: width
            sourceSize: Qt.size(96, 96)
            fillMode: Image.PreserveAspectCrop
            source: root.n.image
        }
        Column {
            spacing: 2
            T {
                width: Theme.ch(root.textCells)
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                font.bold: true
                text: root.n.summary
            }
            T {
                visible: text !== ""
                width: Theme.ch(root.textCells)
                wrapMode: Text.Wrap
                maximumLineCount: 6
                elide: Text.ElideRight
                color: Theme.c.subtext0
                text: root.n.body
            }
        }
    }
    Actions { n: root.n }
}
