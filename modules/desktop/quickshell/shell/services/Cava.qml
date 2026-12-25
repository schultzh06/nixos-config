pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Sound levels from cava, 0 to 70, with the bass in the middle. It only runs while
// something plays.
Singleton {
    id: root

    property var levels: []

    Process {
        id: cava
        command: ["cava", "-p", Quickshell.shellPath("services/cava.conf")]
        running: Media.playing
        stdout: SplitParser {
            onRead: line => root.levels = line.split(";").slice(0, -1).map(Number)
        }
        onRunningChanged: if (!running) root.levels = []
    }
}
