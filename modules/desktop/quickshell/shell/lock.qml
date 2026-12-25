import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs
import qs.lock

// The lock screen. The `lock` script (desktop/lock/lock) runs it, and reads the exit
// code: 10 is unlocked, 11 is refused, and anything else is a crash.
// It is a separate program from the bar, so nothing that happens to the bar can
// unlock it. If it crashes, mango keeps the session locked until another one
// takes over.
ShellRoot {
    id: root

    Component.onCompleted: Quickshell.watchFiles = false // no reloads while locked

    QtObject {
        id: login
        property string password: ""
        property string note: "" // why the last try failed
        property int fails: 0
        property bool caps: false
        readonly property bool checking: pam.active

        function type(text) { password = text; note = ""; }
        function submit() {
            if (checking || password === "") return;
            note = "";
            if (!pam.start()) failed("can't check passwords");
        }
        function failed(why) { password = ""; note = why; }
    }

    PamContext {
        id: pam
        config: "swaylock" // /etc/pam.d/swaylock, from lock.nix
        onResponseRequiredChanged: if (responseRequired) respond(login.password)
        onCompleted: result => {
            if (result === PamResult.Success) {
                login.password = "";
                lock.locked = false; // the only place that unlocks
                Qt.exit(10);
                return;
            }
            if (result === PamResult.Failed) login.fails++;
            login.failed(result === PamResult.Failed ? "wrong password" : PamResult.toString(result).toLowerCase());
        }
    }

    // refused, because something else already has the screen locked
    Timer { interval: 3000; running: true; onTriggered: if (!lock.secure) Qt.exit(11) }

    // for the script. There is deliberately nothing here that unlocks.
    IpcHandler {
        target: "lock"
        function secure(): bool { return lock.secure; }
    }

    WlSessionLock {
        id: lock
        locked: true

        WlSessionLockSurface {
            color: Theme.c.base
            Face { anchors.fill: parent; auth: login }
        }
    }
}
