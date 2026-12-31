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

    // Popups bring a bar along over a fullscreen window. It is a second one, since
    // mango lets a fully hidden window draw nothing, not even to move to another
    // layer. The prompt draws its own instead.
    LazyLoader {
        active: (Ui.control || Notifs.history) && Mango.covered(Ui.focusedScreen?.name)
        Bar { modelData: Ui.focusedScreen; raised: true }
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
