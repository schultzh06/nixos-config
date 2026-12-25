import QtQuick
import qs
import qs.services

// Now playing: a terminal marquee that moves one character at a time, over a
// visualizer that fills with color as the song goes on.
Segment {
    id: root
    readonly property int cells: 30
    readonly property string gap: "  ·  "
    readonly property bool fits: Media.track.length <= cells
    property int pos: 0

    visible: Media.track !== ""
    tipTitle: Media.player?.identity.toLowerCase() ?? ""
    tip: () => {
        const p = Media.player;
        if (!p) return "";
        const lines = [p.trackTitle, p.trackArtist, p.trackAlbum].filter(s => s).map(s => s.slice(0, 60));
        if (p.lengthSupported) lines.push(`${Media.time(p.position)} / ${Media.time(p.length)}`);
        return lines.join("\n") + "\n\nleft pause  right next  middle previous  scroll seek";
    }

    onClicked: Media.player.togglePlaying()
    onRightClicked: if (Media.player.canGoNext) Media.player.next()
    onMiddleClicked: if (Media.player.canGoPrevious) Media.player.previous()
    onScrolled: steps => { if (Media.player.canSeek) Media.player.seek(steps * 5); }

    color: "transparent" // a hover color would cover the visualizer
    Visualizer {
        visible: !Theme.wideVisualizer
        parent: root
        z: -1
        x: 1
        width: root.width - 1
        height: root.height
        progress: Media.progress
        rest: root.hovered ? Theme.c.surface2 : Theme.c.surface1
    }
    T {
        height: parent.height
        text: Media.playing ? "▶ " : "‖ "
        color: Media.playing ? Theme.c.text : Theme.c.overlay0
    }
    T {
        height: parent.height
        width: Math.min(implicitWidth, Theme.ch(root.cells))
        clip: true
        color: Media.playing ? Theme.c.text : Theme.c.overlay0
        text: {
            if (root.fits) return Media.track;
            const loop = Array.from(Media.track + root.gap);
            let out = "";
            for (let i = 0; i < root.cells; i++) out += loop[(root.pos + i) % loop.length];
            return out;
        }
    }

    Connections {
        target: Media
        function onTrackChanged() { root.pos = 0; }
    }
    // rests for a moment at the start of each round
    Timer {
        interval: root.pos === 0 ? 2000 : 250
        running: Media.playing && !root.fits
        repeat: true
        onTriggered: root.pos = (root.pos + 1) % Array.from(Media.track + root.gap).length
    }
}
