import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs
import qs.services

// Things worth knowing, shown only while they aren't in their usual state.
// Click one to turn it off.
Row {
    id: root
    required property Item bar
    height: parent.height

    component Flag: Segment {
        property alias text: label.text
        property alias ink: label.color
        bar: root.bar
        T { id: label; height: parent.height; color: Theme.c.yellow }
    }

    Flag {
        visible: Audio.micMuted
        text: "mic off"
        ink: Theme.c.red
        tipTitle: "microphone"
        tip: () => "muted, click to unmute"
        onClicked: Audio.toggleMic()
    }
    Flag {
        visible: Stats.caffeine
        text: "caf"
        tipTitle: "caffeine"
        tip: () => "the screen stays on, click to stop"
        onClicked: Stats.setCaffeine(false)
    }
    Flag {
        visible: PowerProfiles.profile !== PowerProfile.Balanced
        text: PowerProfiles.profile === PowerProfile.Performance ? "perf" : "eco"
        ink: PowerProfiles.profile === PowerProfile.Performance ? Theme.c.peach : Theme.c.green
        tipTitle: "power profile"
        tip: () => "click for balanced"
        onClicked: PowerProfiles.profile = PowerProfile.Balanced
    }
    Flag {
        visible: Stats.vpn
        text: "vpn"
        ink: Theme.c.green
        tipTitle: "vpn"
        tip: () => "proton is up"
        onClicked: Ui.control = true
    }
}
