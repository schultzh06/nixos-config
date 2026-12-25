import QtQuick
import Quickshell
import qs
import qs.services

// Click to mute, scroll to change, right click for the mixer.
Segment {
    tipTitle: "volume"
    tip: () => `${Audio.sink?.description ?? "no output"}\n\nleft mute  right mixer  scroll change`
    onClicked: Audio.toggleMute()
    onRightClicked: Ui.launch(["kitty", "--class", "kitty-float", "-e", "wiremix"])
    onScrolled: steps => Audio.setVolume(Audio.volume + steps * 0.05)

    T { height: parent.height; text: "vol "; color: Theme.label }
    Meter { value: Audio.volume; color: Audio.muted ? Theme.c.overlay0 : Theme.c.accent }
    T {
        height: parent.height
        text: Audio.muted ? " off" : `${Math.round(Audio.volume * 100)}%`.padStart(4)
        color: Audio.muted ? Theme.c.red : Theme.c.text
    }
}
