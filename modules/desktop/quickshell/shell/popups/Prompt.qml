import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.bar
import qs.services
import "../services/Calc.js" as Calc
import "../services/Match.js" as Match

// Turns the bar into a prompt, with the matches in a box above it and the best
// one nearest, like fzf. `run>` starts apps, does sums, and runs !commands in a
// terminal. `scratch>` picks a scratchpad or a minimized window. The `menu` script
// uses it for any list.
PanelWindow {
    id: root

    readonly property var what: Ui.prompt ?? ({ title: "" })
    readonly property bool isMenu: what.dir !== undefined
    readonly property bool isRun: what.title === "run" && !isMenu
    readonly property string scripts: Quickshell.env("HOME") + "/.config/mango/"
    readonly property int rows: 14
    property int selected: 0 // into `matches`, 0 is the best
    property int first: 0 // the match on the lowest row
    readonly property string query: input.text

    // Entries are { text, icon, image, preview, raw } for menus, or { text, note, run, id, section }.
    readonly property var entries: isMenu ? menuEntries() : isRun ? runEntries() : scratchEntries()
    readonly property var matches: {
        const q = query.trim();
        if (isRun && q.startsWith("!")) {
            const command = q.slice(1).trim();
            return command ? [{ text: command, note: "run in a terminal", run: () => terminal(command) }] : [];
        }
        let found = entries;
        if (q !== "") {
            found = entries
                .map((e, i) => ({ e: e, i: i, s: Math.max(Match.score(q, e.text, true), Match.score(q, e.more ?? "", false) * 0.4) }))
                .filter(m => m.s > 0)
                // equal matches: the ones used most, then the given order
                .sort((a, b) => b.s - a.s || (b.e.uses ?? 0) - (a.e.uses ?? 0) || a.i - b.i)
                .map(m => m.e);
        }
        const sum = isRun ? Calc.calc(q) : null;
        if (sum !== null)
            found = [{ text: `= ${sum}`, note: "enter copies", run: () => Quickshell.execDetached(["wl-copy", sum]) }, ...found];
        return found;
    }

    onQueryChanged: { selected = 0; first = 0; }

    function menuEntries() {
        return items.text().split("\n").filter(l => l !== "").map(line => {
            // After a NUL come pairs of key and value, like in rofi and fuzzel:
            // icon, display (shown instead), image and preview (files to show beside it).
            const [raw, extra] = line.split("\0");
            const more = (extra ?? "").split("\x1f"), entry = { raw: raw };
            for (let i = 0; i + 1 < more.length; i += 2) entry[more[i]] = more[i + 1];
            entry.text = (entry.display ?? raw).replace(/\t/g, "  ");
            return entry;
        });
    }

    function scratchEntries() {
        const minimized = Mango.minimized.map(c => ({
            section: "minimized",
            text: Mango.appName(c),
            more: `${c.title} ${c.appid} minimized`,
            note: c.title,
            run: () => Mango.restore(c)
        }));
        const pads = Scratch.list.map(s => ({
            section: minimized.length > 0 ? "scratchpads" : "",
            text: s.name,
            more: s.appid,
            note: Scratch.windowOf(s) ? "running" : "starts " + s.command[0],
            run: () => Scratch.pick(s)
        }));
        return [...pads, ...minimized];
    }

    function runEntries() {
        const uses = history.uses;
        const script = (name, note, ...command) =>
            ({ id: `:${name}`, text: name, note: note, run: () => Quickshell.execDetached(command) });
        const apps = [...DesktopEntries.applications.values].filter(a => !a.noDisplay).map(a => ({
            id: a.id,
            text: a.name,
            note: a.genericName || a.comment,
            more: [a.genericName, a.comment, a.id, ...(a.keywords ?? [])].join(" "),
            run: () => Ui.launch(a.runInTerminal ? ["kitty", ...a.command] : a.command, a.workingDirectory)
        }));
        const menus = [
            script("theme", "menu", Quickshell.env("HOME") + "/.config/theme/theme"),
            script("layout", "menu", scripts + "layout-menu"),
            script("clipboard", "menu", scripts + "clipboard-menu"),
            script("power", "menu", scripts + "power-menu"),
            { id: ":control", text: "control", note: "control center", run: () => Ui.control = true }
        ];
        return [...apps, ...menus]
            .map(e => { e.uses = uses[e.id] ?? 0; return e; })
            .sort((a, b) => b.uses - a.uses || a.text.localeCompare(b.text));
    }

    function terminal(command) {
        // stays open afterwards, so the output can be read
        Ui.launch(["kitty", "--hold", "sh", "-c", command]);
    }

    function accept() {
        const entry = matches[selected];
        if (!entry) return;
        if (isMenu) { Ui.answer(entry.raw); return; }
        if (entry.id) {
            const uses = Object.assign({}, history.uses);
            uses[entry.id] = (uses[entry.id] ?? 0) + 1;
            history.uses = uses;
            store.writeAdapter();
        }
        Ui.answer("");
        entry.run();
    }

    function move(by) {
        const n = matches.length;
        if (n === 0) return;
        selected = (selected + by + n) % n;
        first = Math.max(selected - rows + 1, Math.min(first, selected));
    }

    screen: Ui.focusedScreen
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    FileView {
        id: items
        path: root.isMenu ? root.what.dir + "/items" : ""
        blockLoading: true
    }
    // how often each entry was picked
    FileView {
        id: store
        path: Quickshell.statePath("prompt.json")
        blockLoading: true
        printErrors: false
        JsonAdapter { id: history; property var uses: ({}) }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: Ui.answer("")
        onWheel: event => root.move(event.angleDelta.y > 0 ? 1 : -1)
    }

    Box {
        id: box
        visible: root.matches.length > 0
        title: root.what.title
        y: root.height - Theme.barHeight - height - 4

        Column {
            Repeater {
                model: Math.min(root.rows, root.matches.length)

                Column {
                    id: spot
                    required property int index
                    // the first line of a section gets its name above it
                    readonly property string section: line.entry?.section ?? ""
                    readonly property bool heads: root.query.trim() === "" && section !== ""
                        && (index === 0 || root.matches[line.at + 1]?.section !== section)

                    T {
                        visible: spot.heads
                        x: Theme.ch(0.5)
                        height: line.height
                        text: `-- ${spot.section} --`
                        color: Theme.label
                    }
                    Rectangle {
                        id: line
                        readonly property int at: root.first + Math.min(root.rows, root.matches.length) - 1 - spot.index
                        readonly property var entry: root.matches[at] ?? null
                        readonly property bool chosen: at === root.selected
                        width: Theme.ch(72)
                        height: Math.round(Theme.fontSize * 1.7)
                        color: chosen ? Theme.c.surface0 : "transparent"

                        T { x: Theme.ch(0.5); height: parent.height; visible: line.chosen; text: ">"; color: Theme.c.accent }
                        Image {
                            id: icon
                            x: Theme.ch(2)
                            anchors.verticalCenter: parent.verticalCenter
                            visible: source != ""
                            width: line.entry?.image ? Theme.ch(5) : 16
                            height: 16
                            asynchronous: true
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.height: 32
                            source: {
                                const file = line.entry?.image || line.entry?.icon;
                                return file ? "file://" + file : "";
                            }
                        }
                        T {
                            id: name
                            x: icon.visible ? icon.x + icon.width + Theme.ch(1) : Theme.ch(2)
                            height: parent.height
                            width: Math.min(implicitWidth, parent.width - x - Theme.ch(1))
                            elide: Text.ElideRight
                            text: line.entry?.text ?? ""
                            color: line.chosen ? Theme.c.text : Theme.c.subtext0
                        }
                        T {
                            x: Math.max(Theme.ch(28), name.x + name.width + Theme.ch(2))
                            height: parent.height
                            width: parent.width - x - Theme.ch(1)
                            visible: width > Theme.ch(4)
                            elide: Text.ElideRight
                            text: line.entry?.note ?? ""
                            color: Theme.c.overlay0
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onPositionChanged: root.selected = line.at
                            onClicked: { root.selected = line.at; root.accept(); }
                        }
                    }
                }
            }
        }
    }

    // the selected image, or text too long for its line
    Box {
        id: preview
        readonly property var entry: root.matches[root.selected] ?? null
        readonly property real most: root.width - x - Theme.ch(5)
        visible: picture.status === Image.Ready || words.text !== ""
        title: "preview"
        x: box.width + Theme.ch(1)
        y: root.height - Theme.barHeight - height - 4

        Image {
            id: picture
            // shrunk to fit, never enlarged
            readonly property real shrink: Math.min(1, preview.most / implicitWidth, root.height * 0.5 / implicitHeight)
            visible: status === Image.Ready
            width: visible ? implicitWidth * shrink : 0
            height: visible ? implicitHeight * shrink : 0
            mipmap: true
            source: preview.entry?.image ? "file://" + preview.entry.image : ""
        }
        T {
            id: words
            visible: text !== ""
            width: Math.min(implicitWidth, preview.most, Theme.ch(100))
            wrapMode: Text.Wrap
            maximumLineCount: 26
            elide: Text.ElideRight
            text: preview.entry?.preview ? file.text().slice(0, 5000).replace(/\t/g, "    ").replace(/\s+$/, "") : ""
        }
        FileView {
            id: file
            path: preview.entry?.preview ?? ""
            blockLoading: true
            printErrors: false
        }
    }

    // over the bar, which hides its own text meanwhile
    Item {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: Theme.barHeight

        // the bar itself is behind a fullscreen window
        Rectangle {
            anchors.fill: parent
            visible: Mango.covered(root.screen?.name)
            color: Theme.alpha(Theme.c.base, Theme.opacity)
        }
        T {
            id: label
            x: Theme.ch(1.5)
            height: parent.height
            text: root.what.title + "> "
            font.bold: true
            color: Theme.c.accent
        }
        TextInput {
            id: input
            anchors { left: label.right; right: hints.left; top: parent.top; bottom: parent.bottom }
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            focus: true
            color: Theme.c.text
            selectionColor: Theme.c.accent
            selectedTextColor: Theme.c.base
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            cursorDelegate: Rectangle { width: Theme.ch(1); color: Theme.alpha(Theme.c.accent, 0.7) }

            Keys.onPressed: event => {
                const ctrl = event.modifiers & Qt.ControlModifier;
                const key = event.key;
                event.accepted = true;
                if (key === Qt.Key_Escape || ctrl && (key === Qt.Key_C || key === Qt.Key_G)) Ui.answer("");
                else if (key === Qt.Key_Return || key === Qt.Key_Enter) root.accept();
                else if (key === Qt.Key_Up || key === Qt.Key_Tab || ctrl && (key === Qt.Key_K || key === Qt.Key_P)) root.move(1);
                else if (key === Qt.Key_Down || key === Qt.Key_Backtab || ctrl && (key === Qt.Key_J || key === Qt.Key_N)) root.move(-1);
                else if (ctrl && key === Qt.Key_U) text = "";
                else if (ctrl && key === Qt.Key_W) text = text.replace(/\S+\s*$/, "");
                else event.accepted = false;
            }
        }
        T {
            anchors.left: input.left
            anchors.leftMargin: Theme.ch(2)
            height: parent.height
            visible: input.text === "" && root.isRun
            text: "app, 2*21, !command"
            color: Theme.label
        }
        T {
            id: hints
            anchors.right: parent.right
            anchors.rightMargin: Theme.ch(1)
            height: parent.height
            text: `${root.matches.length}/${root.entries.length}  ↑↓ move  ⏎ pick  esc close`
            color: Theme.label
        }
    }
}
