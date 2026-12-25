pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Named scratchpads: floating windows to call up on any tag. Hiding one leaves the
// app running. The search also lists minimized windows (popups/Prompt.qml). From a keybind: qs ipc call scratch toggle
Singleton {
    id: root

    // `name` is for the bar and the search. `appid` is the window's, as shown by
    // `mmsg get all-clients`. Each also needs a rule in mango's config.conf:
    // window_rule=is_named_scratchpad:1,width:1300,height:850,app_id:APPID
    readonly property var list: [
        { name: "spot", appid: "Spotify", command: ["spotify"] },
        { name: "term", appid: "sp-term", command: ["kitty", "--class", "sp-term"] }
    ]

    function windowOf(scratch) { return Mango.clients.find(c => c.appid === scratch.appid) ?? null; }

    // The one showing on a monitor. Mango allows one at a time (single_scratchpad).
    function openOn(monitor) {
        return Mango.clients.find(c => c.monitor === monitor && c.is_namedscratchpad && c.is_visible && !c.is_minimized) ?? null;
    }
    function nameOf(client) {
        return list.find(s => s.appid === client.appid)?.name ?? Mango.appName(client);
    }

    // Shows or hides a window. Mango takes a regex, and a command for when the window
    // has just closed: `true` does nothing.
    function flip(appid) {
        Mango.dispatch("toggle_named_scratchpad", `^${appid.replace(/[.+*?()[\]{}|^$\\]/g, "\\$&")}$`, "none", "true");
    }

    function pick(scratch) {
        if (windowOf(scratch)) flip(scratch.appid);
        else Ui.launch(scratch.command);
    }

    // Hides the open one, whichever it is, or else opens the search.
    function toggle(monitor) {
        const open = openOn(monitor);
        if (Ui.prompt?.title === "scratch") Ui.answer("");
        else if (open) flip(open.appid);
        else Ui.openPrompt({ title: "scratch" });
    }

    IpcHandler {
        target: "scratch"
        function toggle(): void { root.toggle(Ui.focusedScreen?.name); }
    }
}
