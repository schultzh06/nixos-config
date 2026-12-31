import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs
import qs.bar
import qs.services

// The control center: sound, connections, switches and the session. `/` filters it.
Popup {
    id: root

    readonly property string home: Quickshell.env("HOME")
    property bool wallpaper: false
    property bool filtering: false

    title: "control"
    screen: Ui.focusedScreen
    onDismissed: Ui.control = false
    Component.onCompleted: wallpaperState.running = true

    function tui(cells, ...command) {
        Ui.launch(["kitty", "--class", "kitty-float", "-o", "remember_window_size=no",
            "-o", `initial_window_width=${cells}c`, "-o", "initial_window_height=32c", "-e", ...command]);
        Ui.control = false;
    }

    function startFilter() {
        filtering = true;
        filter.forceActiveFocus();
    }
    function stopFilter() {
        filter.text = "";
        filtering = false;
        takeKeys();
    }

    onKey: event => {
        const line = menu.current;
        switch (event.key) {
        case Qt.Key_J: case Qt.Key_Down: case Qt.Key_Tab: menu.move(1); break;
        case Qt.Key_K: case Qt.Key_Up: case Qt.Key_Backtab: menu.move(-1); break;
        case Qt.Key_H: case Qt.Key_Left: line?.adjusted(-1); break;
        case Qt.Key_L: case Qt.Key_Right: line?.adjusted(1); break;
        case Qt.Key_Return: case Qt.Key_Enter: case Qt.Key_Space: line?.activated(); break;
        case Qt.Key_O: line?.opened(); break;
        case Qt.Key_G: menu.jump(event.modifiers & Qt.ShiftModifier); break;
        case Qt.Key_Q: root.dismissed(); break;
        case Qt.Key_Slash: startFilter(); break;
        }
    }

    Process {
        id: wallpaperState
        command: [root.home + "/.config/mango/wallpaper", "state"]
        stdout: StdioCollector { onStreamFinished: root.wallpaper = text.trim() === "on" }
    }

    Column {
        id: menu
        width: Theme.ch(46)
        property Item current: output
        readonly property string query: filter.text.trim()
        property bool empty: false // nothing matches

        // Picks the best match, once the lines have moved to their new places.
        onQueryChanged: Qt.callLater(settle)
        function settle() {
            forceLayout();
            const all = lines();
            empty = all.length === 0;
            if (query !== "") current = all.reduce((best, l) => !best || l.score > best.score ? l : best, null);
            else if (!current) current = all[0];
        }

        function lines() { return children.filter(c => c.selectable && c.visible).sort((a, b) => a.y - b.y); }
        function move(by) {
            const all = lines();
            if (all.length === 0) return;
            current = all[(all.indexOf(current) + by + all.length) % all.length];
        }
        function jump(end) { const all = lines(); current = all[end ? all.length - 1 : 0]; }

        // sound
        VolumeLine {
            id: output
            list: menu
            label: "output"
            more: "sound audio volume speakers"
            node: Audio.sink
            onOpened: root.tui(105, "wiremix")
        }
        Repeater {
            model: Audio.sinks.length > 1 ? Audio.sinks : []
            ToggleLine {
                required property PwNode modelData
                list: menu
                indent: 2
                labelCells: 0
                on: modelData === Audio.sink
                mark: "(•)"
                unmark: "( )"
                note: Audio.nodeName(modelData)
                terms: note
                more: "output sound audio " + note
                onActivated: Pipewire.preferredDefaultAudioSink = modelData
                onOpened: root.tui(105, "wiremix")
            }
        }
        VolumeLine {
            list: menu
            label: "mic"
            more: "sound audio input microphone"
            available: Audio.source !== null
            node: Audio.source
            onOpened: root.tui(105, "wiremix")
        }
        Repeater {
            model: Audio.streams
            VolumeLine {
                required property PwNode modelData
                list: menu
                label: Audio.streamName(modelData)
                more: "sound audio volume app"
                node: modelData
                onOpened: root.tui(105, "wiremix")
            }
        }
        Rule { list: menu }

        // connections
        ToggleLine {
            readonly property var network: {
                for (const d of Networking.devices.values)
                    if (d.type === DeviceType.Wifi)
                        for (const n of d.networks.values) if (n.connected) return n;
                return null;
            }
            list: menu
            label: "wifi"
            more: "network internet wi-fi " + (network?.name ?? "")
            on: Networking.wifiEnabled
            note: !on ? "off" : network?.name ?? "not connected"
            onActivated: Networking.wifiEnabled = !Networking.wifiEnabled
            onOpened: root.tui(105, "nmtui")
        }
        ToggleLine {
            list: menu
            label: "bluetooth"
            available: Bluetooth.defaultAdapter !== null
            on: Bluetooth.defaultAdapter?.enabled ?? false
            onActivated: Bluetooth.defaultAdapter.enabled = !on
            onOpened: root.tui(105, "bluetui")
        }
        Repeater {
            model: (Bluetooth.defaultAdapter?.enabled ?? false)
                ? Bluetooth.devices.values.filter(d => d.paired) : []
            ToggleLine {
                required property BluetoothDevice modelData
                list: menu
                indent: 2
                labelCells: 0
                on: modelData.connected
                terms: modelData.name
                more: "bluetooth " + modelData.name
                note: modelData.name + (modelData.batteryAvailable ? ` ${Math.round(modelData.battery * 100)}%` : "")
                    + (modelData.state === BluetoothDeviceState.Connecting ? " …" : "")
                onActivated: on ? modelData.disconnect() : modelData.connect()
                onOpened: root.tui(105, "bluetui")
            }
        }
        ToggleLine {
            list: menu
            label: "vpn"
            more: "network proton wireguard"
            on: Stats.vpn
            note: on ? "proton" : "off"
            // wg-quick asks for the password
            onActivated: root.tui(105, "sudo", "wg-quick", on ? "down" : "up", "proton")
        }
        Rule { list: menu }

        // switches
        ChoiceLine {
            readonly property var profiles: PowerProfiles.hasPerformanceProfile
                ? [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]
                : [PowerProfile.PowerSaver, PowerProfile.Balanced]
            list: menu
            label: "power"
            more: "profile eco balanced performance"
            labelCells: 11 // lines the words up with the boxes
            options: ["eco", "balanced", "perf"].slice(0, profiles.length)
            index: profiles.indexOf(PowerProfiles.profile)
            onPicked: i => PowerProfiles.profile = profiles[i]
        }
        ToggleLine {
            list: menu
            label: "caffeine"
            more: "screen idle sleep awake"
            on: Stats.caffeine
            note: on ? "screen stays on" : "off"
            onActivated: Stats.setCaffeine(!on)
        }
        ToggleLine {
            list: menu
            label: "dnd"
            more: "do not disturb notifications"
            on: Notifs.dnd
            note: on ? "only critical notifications" : "off"
            onActivated: Notifs.dnd = !on
        }
        ToggleLine {
            list: menu
            label: "wallpaper"
            more: "background"
            on: root.wallpaper
            onActivated: {
                Quickshell.execDetached([root.home + "/.config/mango/wallpaper", on ? "off" : "on"]);
                root.wallpaper = !root.wallpaper;
            }
        }
        Rule { list: menu }

        // Leaving loses work, so those need a second Enter.
        ChoiceLine {
            id: session
            property bool sure: false
            list: menu
            label: sure ? "sure?" : "session"
            terms: "session"
            more: "power " + options.join(" ")
            labelCells: 9
            ink: sure ? Theme.c.red : Theme.c.accent
            options: ["lock", "suspend", "logout", "reboot", "off"]
            onPicked: i => { if (i !== index) sure = false; index = i; }
            onSelectedChanged: sure = false
            // "/reboot" goes to that word, anything else back to the harmless one
            Connections {
                target: menu
                function onQueryChanged() {
                    const word = menu.query.toLowerCase().split(/\s+/).pop();
                    session.sure = false;
                    session.index = Math.max(0, word.length < 2 ? 0 : session.options.findIndex(o => o.startsWith(word)));
                }
            }
            onActivated: {
                if (index >= 2 && !sure) { sure = true; return; }
                const commands = ["lock", "lock && systemctl suspend", "mmsg dispatch quit",
                    "systemctl reboot", "systemctl poweroff"];
                Quickshell.execDetached(["sh", "-c", commands[index]]);
                Ui.control = false;
            }
        }
        T { visible: menu.empty; x: Theme.ch(2); text: "no match"; color: Theme.c.overlay0 }
        Rule { list: menu }
        T {
            visible: !root.filtering
            x: Theme.ch(2)
            text: "j/k move  h/l set  ⏎ toggle  o open  / find"
            color: Theme.c.overlay0
        }
        Item {
            visible: root.filtering
            width: menu.width
            height: slash.height
            T { id: slash; x: Theme.ch(0.5); text: "/"; color: Theme.c.accent }
            TextInput {
                id: filter
                anchors { left: slash.right; leftMargin: Theme.ch(0.5); right: hint.left; rightMargin: Theme.ch(1) }
                clip: true
                color: Theme.c.text
                selectionColor: Theme.c.accent
                selectedTextColor: Theme.c.base
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                cursorDelegate: Rectangle { width: Theme.ch(1); color: Theme.alpha(Theme.c.accent, 0.7) }

                Keys.onPressed: event => {
                    const ctrl = event.modifiers & Qt.ControlModifier;
                    const key = event.key, line = menu.current;
                    event.accepted = true;
                    if (key === Qt.Key_Escape || ctrl && (key === Qt.Key_C || key === Qt.Key_G)) root.stopFilter();
                    else if (key === Qt.Key_Backspace && text === "") root.stopFilter();
                    else if (key === Qt.Key_Return || key === Qt.Key_Enter) line?.activated();
                    else if (key === Qt.Key_Down || key === Qt.Key_Tab || ctrl && (key === Qt.Key_J || key === Qt.Key_N)) menu.move(1);
                    else if (key === Qt.Key_Up || key === Qt.Key_Backtab || ctrl && (key === Qt.Key_K || key === Qt.Key_P)) menu.move(-1);
                    else if (key === Qt.Key_Left) line?.adjusted(-1);
                    else if (key === Qt.Key_Right) line?.adjusted(1);
                    else if (ctrl && key === Qt.Key_O) line?.opened();
                    else if (ctrl && key === Qt.Key_U) text = "";
                    else if (ctrl && key === Qt.Key_W) text = text.replace(/\S+\s*$/, "");
                    else event.accepted = false;
                }
            }
            T { id: hint; anchors.right: parent.right; anchors.rightMargin: Theme.ch(1); text: "⏎ toggle  ←→ set  esc clear"; color: Theme.c.overlay0 }
        }
    }
}
