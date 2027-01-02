import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

PanelWindow {
    id: window
    required property ShellScreen modelData
    readonly property string monitor: modelData.name
    property bool raised: false // the copy shown over a fullscreen window, see shell.qml
    readonly property bool compact: modelData.width < modelData.height // less on a portrait monitor

    screen: modelData
    anchors { left: true; right: true; bottom: true }
    implicitHeight: Theme.barHeight
    color: Theme.alpha(Theme.c.base, Theme.opacity)
    exclusionMode: raised ? ExclusionMode.Ignore : ExclusionMode.Auto
    WlrLayershell.namespace: raised ? "shell" : "bar"
    WlrLayershell.layer: raised ? WlrLayer.Overlay : WlrLayer.Top
    // The copy may be above the popup's window. Let clicks through to that one,
    // which closes the popup, as it does without a fullscreen window.
    mask: raised ? nothing : null
    Region { id: nothing }

    Item {
        id: bar
        anchors.fill: parent

        // tooltips wait a moment, like a normal desktop's
        property Item waiting: null
        function showTip(item) { waiting = item; delay.restart(); }
        function hideTip(item) {
            if (waiting === item) waiting = null;
            if (tip.target === item) tip.target = null;
        }
        function toggleMenu(where, trayItem) {
            if (menu.visible && menu.item === trayItem) menu.close();
            else menu.open(where, trayItem);
        }
        Timer { id: delay; interval: 350; onTriggered: if (!menu.visible) tip.target = bar.waiting }

        Visualizer {
            visible: Theme.wideVisualizer && Media.track !== ""
            anchors.fill: parent
            progress: Media.progress
            done: Theme.alpha(Theme.c.accent, 0.22)
            rest: Theme.alpha(Theme.c.surface1, 0.6)
        }

        // The prompt opens on top, so make room for it. Not with `visible`: hidden
        // rows would lose their layout.
        Item {
            anchors.fill: parent
            opacity: Ui.prompt !== null && window.screen === Ui.focusedScreen ? 0 : 1

            Row {
                id: left
                height: parent.height
                Start { bar: bar }
                Tags { bar: bar; monitor: window.monitor }
                Scratchpad { bar: bar; monitor: window.monitor }
                Layout { bar: bar; monitor: window.monitor }
                NowPlaying { bar: bar; visible: !window.compact }
            }

            // closes the left side, also when no window follows
            Rectangle {
                anchors.left: left.right
                width: 1
                height: parent.height
                color: Theme.c.surface1
            }

            // takes the space the two sides leave
            Tasks {
                bar: bar
                monitor: window.monitor
                anchors.left: left.right
                anchors.right: right.left
            }

            Row {
                id: right
                anchors.right: parent.right
                height: parent.height
                Flags { bar: bar }
                Volume { bar: bar; visible: !window.compact }
                Sys { bar: bar }
                Network { bar: bar; visible: !window.compact }
                Tray { bar: bar }
                Clip { bar: bar }
                Messages { bar: bar }
                Clock { bar: bar; compact: window.compact }
            }
        }
    }

    Tip { id: tip; screen: window.screen }
    TrayMenu { id: menu; screen: window.screen }
}
