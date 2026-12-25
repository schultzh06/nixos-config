pragma Singleton
import Quickshell
import Quickshell.Io

// Which popups are open. From a keybind: qs ipc call control toggle
Singleton {
    id: root

    property bool control: false
    // null, { title: "run" }, or for the `menu` script { title, dir }
    property var prompt: null
    readonly property ShellScreen focusedScreen: Quickshell.screens
        .find(s => s.name === Mango.monitors.find(m => m.active)?.name) ?? Quickshell.screens[0] ?? null

    function openPrompt(what) {
        answer("");
        control = false;
        prompt = what;
    }

    // Closes the prompt. A script waiting on it gets the picked line, or nothing.
    function answer(line) {
        const dir = prompt?.dir;
        prompt = null;
        if (dir) Quickshell.execDetached(["sh", "-c", '[ -p "$1/pick" ] && printf %s "$2" > "$1/pick"', "sh", dir, line]);
    }

    // Starts an app without the paths that Quickshell's wrapper adds for itself,
    // which would point other Qt apps at the wrong plugins.
    function launch(command, dir) {
        Quickshell.execDetached({
            command: command,
            workingDirectory: dir || Quickshell.env("HOME"),
            environment: {
                NIXPKGS_QT6_QML_IMPORT_PATH: null,
                XDG_ACTIVATION_TOKEN: null,
                QT_PLUGIN_PATH: (Quickshell.env("QT_PLUGIN_PATH") ?? "").split(":")
                    .filter(p => !p.startsWith("/nix/store/")).join(":")
            }
        });
    }

    IpcHandler {
        target: "control"
        function toggle(): void { root.answer(""); root.control = !root.control; }
    }
    IpcHandler {
        target: "prompt"
        function run(): void {
            if (root.prompt?.title === "run") root.answer("");
            else root.openPrompt({ title: "run" });
        }
        // for the `menu` script: DIR has the lines in `items` and a fifo, `pick`
        function menu(title: string, dir: string): string {
            root.openPrompt({ title: title, dir: dir });
            return "ok";
        }
    }
}
