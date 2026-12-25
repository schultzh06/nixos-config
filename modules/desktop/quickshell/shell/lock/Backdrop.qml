import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import qs

// The theme's wallpaper, blurred and dimmed, or the plain base color when it's off
// (see ~/.config/mango/wallpaper). Mango can't blur behind a lock screen.
Rectangle {
    id: root
    color: Theme.c.base

    Process {
        running: true
        command: ["sh", "-c", '[ "$(~/.config/mango/wallpaper state)" = on ] && cat ~/.config/theme/generated/wallpaper']
        stdout: StdioCollector {
            onStreamFinished: if (text.trim()) image.source = `file://${Quickshell.env("HOME")}/Pictures/wallpapers/${text.trim()}`
        }
    }

    // drawn once and kept, so the animations above don't blur it again each frame
    Item {
        anchors.fill: parent
        layer.enabled: true
        opacity: image.status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 300 } }

        Image {
            id: image
            anchors.fill: parent
            visible: false
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            sourceSize.height: 540
        }
        MultiEffect {
            anchors.fill: parent
            source: image
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1
            blurMax: 40
        }
        Rectangle { anchors.fill: parent; color: Theme.alpha(Theme.c.base, 0.45) }
    }
}
