import QtQuick
import qs
import qs.services

// Windows on the tags now shown and any minimized ones, with tmux-like flags after the name:
// * focused  Z maximized  F fullscreen  ~ floating  _ minimized  ! urgent
Item {
    id: root
    required property Item bar
    required property string monitor
    readonly property var windows: Mango.onActiveTags(monitor)
    readonly property int most: 50 // cells per window

    // The width each window may take. Short ones get what they need and the long
    // ones share the rest.
    readonly property real share: {
        const wants = windows
            .map(w => Theme.ch(3 + Mango.appName(w).length + flags(w).length + w.title.length))
            .sort((a, b) => a - b);
        let room = width;
        for (let i = 0; i < wants.length; i++) {
            const even = room / (wants.length - i);
            if (wants[i] > even) return Math.min(Theme.ch(most), Math.floor(even));
            room -= wants[i];
        }
        return Theme.ch(most);
    }

    height: parent.height
    clip: true

    function flags(c) {
        return (c.is_focused ? "*" : "") + (c.is_maximized ? "Z" : "") + (c.is_fullscreen ? "F" : "")
            + (c.is_floating ? "~" : "") + (c.is_minimized ? "_" : "") + (c.is_urgent ? "!" : "");
    }

    Row {
        height: parent.height
        Repeater {
            model: root.windows

            Segment {
                id: task
                required property var modelData
                readonly property string app: Mango.appName(modelData)
                readonly property real room: root.share - 2 * Theme.ch(pad) - name.implicitWidth
                bar: root.bar
                color: modelData.is_focused || hovered ? Theme.c.surface0 : "transparent"

                tipTitle: app
                tip: () => modelData.title.slice(0, 90) + "\n\nleft focus  middle close  right minimize"

                onClicked: modelData.is_minimized ? Mango.restore(modelData) : Mango.dispatchTo(modelData, "focusid")
                onMiddleClicked: Mango.dispatchTo(modelData, "killclient")
                onRightClicked: modelData.is_minimized ? Mango.restore(modelData) : Mango.dispatchTo(modelData, "minimized")

                T {
                    id: name
                    height: parent.height
                    text: task.app + root.flags(task.modelData)
                    color: task.modelData.is_urgent ? Theme.c.red
                        : task.modelData.is_focused ? Theme.c.accent
                        : task.modelData.is_minimized ? Theme.c.overlay0 : Theme.c.subtext0
                }
                T {
                    height: parent.height
                    visible: task.room > Theme.ch(5)
                    width: Math.min(implicitWidth, Math.max(0, task.room))
                    elide: Text.ElideRight
                    text: " " + task.modelData.title
                    color: task.modelData.is_focused ? Theme.c.text : Theme.c.overlay0
                }

                // the focused window, marked where the bar meets the screen
                Rectangle {
                    parent: task
                    visible: task.modelData.is_focused
                    width: parent.width
                    height: 2
                    color: Theme.c.accent
                }
            }
        }
    }
}
