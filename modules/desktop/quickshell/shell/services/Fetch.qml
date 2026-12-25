pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs

// What fastfetch prints, again every few seconds, for the lock screen.
Singleton {
    id: root

    // Each line is { icon, html }: the key glyph, and the rest in its colors.
    property var lines: []
    // the logo's shape, from the file that `nixfetch.py --write-logo` makes
    property var logo: []
    // which of the two sets of arms each of its characters is in, 1 or 2
    property var arms: []
    property int unread: 0

    readonly property var ansi: [Theme.c.surface1, Theme.c.red, Theme.c.green, Theme.c.yellow,
        Theme.c.blue, Theme.c.peach, Theme.c.teal, Theme.c.subtext0]

    function parse(line) {
        let html = "", icon = "", col = 0, color = Theme.c.text;
        const add = text => {
            let out = "";
            for (const ch of Array.from(text)) {
                const code = ch.codePointAt(0);
                col++;
                // icons are drawn separately, so the logo's colors can flow through them
                if (icon === "" && (code >= 0xe000 && code <= 0xf8ff || code >= 0xf0000)) { icon = ch; out += "&nbsp;"; }
                else out += { " ": "&nbsp;", "<": "&lt;", ">": "&gt;", "&": "&amp;" }[ch] ?? ch;
            }
            if (out !== "") html += `<font color="${color}">${out}</font>`;
        };
        const escape = /\x1b\[([0-9;?]*)([A-Za-z])/g;
        let from = 0, m;
        while ((m = escape.exec(line)) !== null) {
            add(line.slice(from, m.index));
            from = escape.lastIndex;
            if (m[2] === "G") add(" ".repeat(Math.max(0, Number(m[1]) - 1 - col))); // go to a column
            if (m[2] !== "m") continue;
            const n = m[1].split(";").map(Number);
            if (n[0] === 38 && n[1] === 2) color = Qt.rgba(n[2] / 255, n[3] / 255, n[4] / 255, 1);
            else if (n[0] === 0) color = Theme.c.text;
            else if (n[0] >= 30 && n[0] <= 37) color = ansi[n[0] - 30];
            else if (n[0] >= 90 && n[0] <= 97) color = Qt.lighter(ansi[n[0] - 90], 1.15);
        }
        add(line.slice(from));
        return { icon: icon, html: html };
    }

    FileView {
        path: Quickshell.env("HOME") + "/.config/fastfetch/nix.raw"
        onLoaded: root.logo = text().replace(/\x1b\[[0-9;?]*[A-Za-z]/g, "").replace(/\n+$/, "").split("\n")
    }
    FileView {
        path: Quickshell.env("HOME") + "/.config/fastfetch/logo-arms"
        printErrors: false
        onLoaded: root.arms = text().split("\n")
    }
    Process {
        id: fetch
        // zsh in between, or fastfetch would call the lock screen your shell
        command: ["zsh", "-fc", "fastfetch --logo none --pipe false; :"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: if (text !== "") root.lines = text.replace(/\n+$/, "").split("\n").map(root.parse)
        }
    }
    // the bar has the notifications
    Process {
        id: count
        command: ["qs", "ipc", "call", "notifs", "unread"]
        running: true
        stdout: StdioCollector { onStreamFinished: root.unread = parseInt(text) || 0 }
    }
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: { fetch.running = true; count.running = true; }
    }
}
