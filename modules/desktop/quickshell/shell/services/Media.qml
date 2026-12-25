pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    // whatever is playing, or else the first player that has a track
    readonly property MprisPlayer player: {
        const all = Mpris.players.values;
        return all.find(p => p.isPlaying) ?? all.find(p => p.trackTitle) ?? null;
    }
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string track: player
        ? [player.trackArtist, player.trackTitle].filter(s => s).join(" - ") : ""
    readonly property real progress: player && player.lengthSupported && player.length > 0
        ? Math.min(1, player.position / player.length) : 0

    function time(s) {
        s = Math.max(0, Math.floor(s));
        const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60, sec = String(s % 60).padStart(2, "0");
        return h > 0 ? `${h}:${String(m).padStart(2, "0")}:${sec}` : `${m}:${sec}`;
    }

    // Players don't announce their position, it has to be asked for.
    Timer {
        interval: 1000
        running: root.playing
        repeat: true
        onTriggered: root.player.positionChanged()
    }
}
