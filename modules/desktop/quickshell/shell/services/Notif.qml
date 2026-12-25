import QtQuick
import Quickshell.Services.Notifications

// One notification: a copy of its text, so the history outlives the original.
QtObject {
    id: root

    property Notification source: null // null once the app or the user closed it
    property string app: ""
    property string summary: ""
    property string body: ""
    property string image: ""
    property int urgency: NotificationUrgency.Normal
    property bool brief: false // "transient": not worth keeping
    property real time: 0
    property bool shown: false // as a popup
    property bool unread: true
    property bool held: false // the pointer is on it
    readonly property bool critical: urgency === NotificationUrgency.Critical
    readonly property bool open: source !== null
    readonly property var actions: source ? source.actions.filter(a => a.identifier !== "default" && a.text) : []

    signal changed // by the app
    signal finished // the popup's time is up

    // We ask for plain text, but some apps send markup anyway.
    function plain(s) {
        return (s ?? "").replace(/<br\s*\/?>/gi, "\n").replace(/<\/?(b|i|u|a|img|span)\b[^>]*>/gi, "")
            .replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"')
            .replace(/&(#39|apos);/g, "'").replace(/&amp;/g, "&").trim();
    }
    function read() {
        app = (source.appName || source.desktopEntry || "notification").toLowerCase();
        summary = plain(source.summary);
        body = plain(source.body);
        image = source.image || "";
        urgency = source.urgency;
        brief = source.transient;
    }

    // What a click means to the app: usually opening the message
    function activate() {
        source?.actions.find(a => a.identifier === "default")?.invoke();
    }

    property Connections updates: Connections {
        target: root.source
        function onSummaryChanged() { root.read(); root.changed(); }
        function onBodyChanged() { root.read(); root.changed(); }
        function onImageChanged() { root.read(); }
        function onClosed() { root.source = null; root.image = ""; root.shown = false; }
    }

    property Timer timer: Timer {
        // apps may ask for a time in seconds; critical ones wait for you
        interval: root.source?.expireTimeout > 0 ? Math.max(2000, root.source.expireTimeout * 1000) : 5000
        running: root.shown && !root.critical && !root.held
        onTriggered: root.finished()
    }
}
