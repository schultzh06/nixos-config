pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real micVolume: source?.audio?.volume ?? 0
    readonly property bool micMuted: source?.audio?.muted ?? false

    // every output, and every app playing something
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioOutStream)

    function nodeName(node) { return node?.description || node?.nickname || node?.name || "none"; }
    function streamName(node) {
        return (node.properties["application.name"] || node.name || "?").toLowerCase();
    }

    function setVolume(v) {
        if (sink?.audio) sink.audio.volume = Math.max(0, Math.min(1, v));
    }
    function toggleMute() { if (sink?.audio) sink.audio.muted = !muted; }
    function toggleMic() { if (source?.audio) source.audio.muted = !micMuted; }

    // Pipewire only fills in the details of nodes that are being tracked.
    PwObjectTracker { objects: [root.sink, root.source, ...root.streams] }
}
