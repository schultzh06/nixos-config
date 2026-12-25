import QtQuick
import qs
import qs.services

// Windows on the tags now shown and any minimized ones, with tmux-like flags after the name:
// * focused  Z maximized  F fullscreen  ~ floating  ! urgent
// Minimized ones are faded and in brackets.
Item {
    id: root
    required property Item bar
    required property string monitor
    readonly property var windows: Mango.onActiveTags(monitor)
    readonly property int most: 20 // characters of a title, the tooltip has the rest

    // The width each window may take. Short ones get what they need and the long
    // ones share the rest.
    readonly property real share: {
        const wants = windows
            .map(w => Theme.ch(3 + label(w).length + Math.min(most, w.title.length)))
            .sort((a, b) => a - b);
        let room = width;
        for (let i = 0; i < wants.length; i++) {
            const even = room / (wants.length - i);
            if (wants[i] > even) return Math.floor(even);
            room -= wants[i];
        }
        return width;
    }

    height: parent.height
    clip: true

    function flags(c) {
        return (c.is_focused ? "*" : "") + (c.is_maximized ? "Z" : "") + (c.is_fullscreen ? "F" : "")
            + (c.is_floating ? "~" : "") + (c.is_urgent ? "!" : "");
    }

    function label(c) {
        const name = Mango.appName(c) + flags(c);
        return c.is_minimized ? `(${name})` : name;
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
                opacity: modelData.is_minimized && !hovered ? 0.6 : 1
                color: modelData.is_focused || hovered ? Theme.c.surface0 : "transparent"

                tipTitle: app
                tip: () => modelData.title.slice(0, 90) + "\n\nleft focus  middle close  right minimize"

                onClicked: modelData.is_minimized ? Mango.restore(modelData) : Mango.dispatchTo(modelData, "focusid")
                onMiddleClicked: Mango.dispatchTo(modelData, "killclient")
                onRightClicked: modelData.is_minimized ? Mango.restore(modelData) : Mango.dispatchTo(modelData, "minimized")

                T {
                    id: name
                    height: parent.height
                    text: root.label(task.modelData)
                    color: task.modelData.is_urgent ? Theme.c.red
                        : task.modelData.is_focused ? Theme.c.accent
                        : task.modelData.is_minimized ? Theme.c.overlay0 : Theme.c.subtext0
                }
                T {
                    height: parent.height
                    visible: task.room > Theme.ch(5)
                    width: Math.min(implicitWidth, Theme.ch(root.most + 1), Math.max(0, task.room))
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
