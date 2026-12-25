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

// The control center: sound, connections, switches and the session.
Popup {
    id: root

    readonly property string home: Quickshell.env("HOME")
    property bool wallpaper: false

    title: "control"
    screen: Ui.focusedScreen
    onDismissed: Ui.control = false
    Component.onCompleted: wallpaperState.running = true

    function tui(cells, ...command) {
        Ui.launch(["kitty", "--class", "kitty-float", "-o", "remember_window_size=no",
            "-o", `initial_window_width=${cells}c`, "-o", "initial_window_height=32c", "-e", ...command]);
        Ui.control = false;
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

        function lines() { return children.filter(c => c.selectable && c.visible).sort((a, b) => a.y - b.y); }
        function move(by) {
            const all = lines();
            current = all[(all.indexOf(current) + by + all.length) % all.length];
        }
        function jump(end) { const all = lines(); current = all[end ? all.length - 1 : 0]; }

        // sound
        VolumeLine {
            id: output
            list: menu
            label: "output"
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
                onActivated: Pipewire.preferredDefaultAudioSink = modelData
                onOpened: root.tui(105, "wiremix")
            }
        }
        VolumeLine {
            list: menu
            label: "mic"
            visible: Audio.source !== null
            node: Audio.source
            onOpened: root.tui(105, "wiremix")
        }
        Repeater {
            model: Audio.streams
            VolumeLine {
                required property PwNode modelData
                list: menu
                label: Audio.streamName(modelData)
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
            on: Networking.wifiEnabled
            note: !on ? "off" : network?.name ?? "not connected"
            onActivated: Networking.wifiEnabled = !Networking.wifiEnabled
            onOpened: root.tui(105, "nmtui")
        }
        ToggleLine {
            list: menu
            label: "bluetooth"
            visible: Bluetooth.defaultAdapter !== null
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
                note: modelData.name + (modelData.batteryAvailable ? ` ${Math.round(modelData.battery * 100)}%` : "")
                    + (modelData.state === BluetoothDeviceState.Connecting ? " …" : "")
                onActivated: on ? modelData.disconnect() : modelData.connect()
                onOpened: root.tui(105, "bluetui")
            }
        }
        ToggleLine {
            list: menu
            label: "vpn"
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
            labelCells: 11 // lines the words up with the boxes
            options: ["eco", "balanced", "perf"].slice(0, profiles.length)
            index: profiles.indexOf(PowerProfiles.profile)
            onPicked: i => PowerProfiles.profile = profiles[i]
        }
        ToggleLine {
            list: menu
            label: "caffeine"
            on: Stats.caffeine
            note: on ? "screen stays on" : "off"
            onActivated: Stats.setCaffeine(!on)
        }
        ToggleLine {
            list: menu
            label: "dnd"
            on: Notifs.dnd
            note: on ? "only critical notifications" : "off"
            onActivated: Notifs.dnd = !on
        }
        ToggleLine {
            list: menu
            label: "wallpaper"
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
            labelCells: 9
            ink: sure ? Theme.c.red : Theme.c.accent
            options: ["lock", "suspend", "logout", "reboot", "off"]
            onPicked: i => { if (i !== index) sure = false; index = i; }
            onSelectedChanged: sure = false
            onActivated: {
                if (index >= 2 && !sure) { sure = true; return; }
                const commands = ["swaylock -f", "swaylock -f && systemctl suspend", "mmsg dispatch quit",
                    "systemctl reboot", "systemctl poweroff"];
                Quickshell.execDetached(["sh", "-c", commands[index]]);
                Ui.control = false;
            }
        }
        Rule { list: menu }
        T { x: Theme.ch(2); text: "j/k move  h/l change  ⏎ toggle  o open"; color: Theme.c.overlay0 }
    }
}
