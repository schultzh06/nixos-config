import QtQuick
import Quickshell
import qs

// Opens the clipboard history.
Segment {
    tipTitle: "clipboard"
    tip: () => "click for the history"
    onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/mango/clipboard-menu"])

    T { height: parent.height; text: "clip"; color: Theme.label }
}
