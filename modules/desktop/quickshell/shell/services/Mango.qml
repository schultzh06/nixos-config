pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Everything that talks to mango. `mmsg watch` prints one line of JSON per change.
Singleton {
    id: root

    property var monitors: []
    property var clients: []

    function monitor(name) { return monitors.find(m => m.name === name) ?? null; }

    // Whether a fullscreen window hides the bar there
    function covered(name) {
        return clients.some(c => c.monitor === name && c.is_fullscreen && c.is_visible && !c.is_minimized);
    }

    // Windows on one tag, oldest first. The order stays put when focus moves.
    function onTag(monitor, tag) {
        return clients
            .filter(c => c.monitor === monitor && c.tags.includes(tag) && !c.is_swallowedby)
            .sort((a, b) => a.id - b.id);
    }

    // Windows on the tags now shown, then the minimized ones. Those have no tag:
    // mango takes them off it, and restores them to the one you are on.
    function onActiveTags(name) {
        const tags = monitor(name)?.active_tags ?? [];
        return clients
            .filter(c => c.monitor === name && !c.is_swallowedby && !(c.is_minimized && c.is_namedscratchpad)
                && (c.is_minimized || c.is_global || c.tags.some(t => tags.includes(t))))
            .sort((a, b) => a.is_minimized - b.is_minimized || a.id - b.id);
    }

    // Minimized windows, the latest first. Mango keeps them as unnamed scratchpads,
    // and a hidden named scratchpad counts as minimized too, so leave those out.
    readonly property var minimized: clients.filter(c => c.is_minimized && !c.is_namedscratchpad && !c.is_swallowedby)

    // org.kde.dolphin -> dolphin, brave-browser -> brave
    function appName(client) {
        const id = client.appid || "?";
        return id.split(".").pop().replace(/-browser$/, "").toLowerCase();
    }

    // dispatch("view", "2", "0")
    function dispatch(...args) { Quickshell.execDetached(["mmsg", "dispatch", args.join(",")]); }
    // the same, aimed at one window
    function dispatchTo(client, func) {
        Quickshell.execDetached(["mmsg", "dispatch", func, `client,${client.id}`]);
    }

    // restore_minimized can't be aimed at a window, but it prefers the focused one.
    function restore(client) {
        Quickshell.execDetached(["sh", "-c",
            'mmsg dispatch focusid "client,$1" && mmsg dispatch restore_minimized', "sh", String(client.id)]);
    }

    component Watch: Process {
        id: watch
        required property string what
        signal update(var data)
        command: ["mmsg", "watch", what]
        running: true
        stdout: SplitParser {
            onRead: line => {
                try { watch.update(JSON.parse(line)); }
                catch (e) { console.warn(`mmsg ${watch.what}: ${e}`); }
            }
        }
        onExited: retry.start()
        property Timer retry: Timer { interval: 2000; onTriggered: watch.running = true }
    }

    Watch { what: "all-monitors"; onUpdate: data => root.monitors = data.monitors ?? [] }
    Watch { what: "all-clients"; onUpdate: data => root.clients = data.clients ?? [] }
}
