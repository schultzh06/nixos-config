import QtQuick
import qs
import qs.bar
import qs.services

// The song, its visualizer and three buttons
Column {
    id: root
    readonly property int row: Math.round(Theme.fontSize * 1.6)

    component Button: T {
        id: button
        signal clicked
        height: root.row
        color: mouse.containsMouse ? Theme.c.accent : Theme.c.subtext0
        MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; onClicked: button.clicked() }
    }

    T {
        width: parent.width
        height: root.row
        elide: Text.ElideRight
        text: Media.player?.trackTitle ?? ""
        font.bold: true
    }
    T {
        width: parent.width
        height: root.row
        elide: Text.ElideRight
        text: Media.player?.trackArtist ?? ""
        color: Theme.c.subtext0
    }
    Visualizer { width: parent.width; height: root.row; progress: Media.progress; done: Theme.c.accent }
    Item {
        width: parent.width
        height: root.row
        Row {
            spacing: Theme.ch(2)
            Button { text: "|◀"; onClicked: if (Media.player?.canGoPrevious) Media.player.previous() }
            Button { text: Media.playing ? "‖" : "▶"; width: Theme.ch(1); onClicked: Media.player?.togglePlaying() }
            Button { text: "▶|"; onClicked: if (Media.player?.canGoNext) Media.player.next() }
        }
        T {
            anchors.right: parent.right
            height: root.row
            visible: Media.player?.lengthSupported ?? false
            text: visible ? `${Media.time(Media.player.position)} / ${Media.time(Media.player.length)}` : ""
            color: Theme.c.subtext0
        }
    }
}
