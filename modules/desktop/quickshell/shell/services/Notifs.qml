pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// The notification service, in place of mako. The history is only in memory.
Singleton {
    id: root

    readonly property int keep: 50
    property var list: [] // newest first
    readonly property var popups: list.filter(n => n.shown)
    readonly property int unread: list.filter(n => n.unread).length
    property alias dnd: saved.dnd // only critical ones pop up
    property bool history: false // the history popup is open

    onHistoryChanged: {
        if (!history) return;
        for (const n of list) { n.unread = false; n.shown = false; }
    }

    property var before: null // when the notifications from before a reload arrived

    function add(source) {
        if (!before) before = JSON.parse(saved.times); // once: saving replaces it
        source.tracked = true;
        const old = source.lastGeneration; // from before a reload
        const n = entry.createObject(root, { source: source, time: old ? before[source.id] ?? Date.now() : Date.now() });
        n.read();
        n.unread = !old && !history;
        n.changed.connect(() => { n.time = Date.now(); n.unread = !history; show(n); });
        n.finished.connect(() => { n.shown = false; if (n.brief) remove(n); });
        if (!old) show(n);
        list = [n, ...list].sort((a, b) => b.time - a.time);
        for (const extra of list.slice(keep)) remove(extra);
        saveTimes();
    }
    function show(n) {
        n.shown = !history && (!dnd || n.critical);
        if (n.timer.running) n.timer.restart(); // changed while showing
    }
    function remove(n) {
        list = list.filter(m => m !== n);
        n.source?.dismiss();
        n.destroy();
        saveTimes();
    }
    function clear() { for (const n of [...list]) remove(n); }
    function hidePopups() { for (const n of popups) n.shown = false; }
    function activate(n) { n.activate(); remove(n); }

    function saveTimes() {
        const times = {};
        for (const n of list) if (n.source) times[n.source.id] = n.time;
        saved.times = JSON.stringify(times);
    }

    Component { id: entry; Notif {} }

    PersistentProperties {
        id: saved
        reloadableId: "notifications"
        property bool dnd: false
        property string times: "{}" // JSON, as objects can't cross a reload
    }

    NotificationServer {
        keepOnReload: true
        persistenceSupported: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: source => root.add(source)
    }

    IpcHandler {
        target: "notifs"
        function toggle(): void { root.history = !root.history; }
        function dismiss(): void { root.hidePopups(); }
        function clear(): void { root.clear(); }
        function dnd(): void { root.dnd = !root.dnd; }
        function unread(): int { return root.unread; } // for the lock screen
    }
}
