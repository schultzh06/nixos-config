//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Dark
import Quickshell
import qs.bar
import qs.popups
import qs.services

ShellRoot {
    // one bar per monitor
    Variants {
        model: Quickshell.screens
        Bar {}
    }

    // built when opened, so it always starts fresh
    LazyLoader {
        active: Ui.control
        Control {}
    }
    LazyLoader {
        active: Ui.prompt !== null
        Prompt {}
    }
    LazyLoader {
        active: Notifs.history
        History {}
    }
    Osd {}
    Toasts {}
}
