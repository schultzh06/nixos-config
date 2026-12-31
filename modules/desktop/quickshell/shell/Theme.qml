pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colors, font and the character grid. Everything is sized in cells, the space
// of one character, which is what makes it look like a terminal.
Singleton {
    id: root

    readonly property alias c: colors

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 13
    readonly property real cell: metrics.advanceWidth("0")
    readonly property int barHeight: 28
    readonly property string primary: "DP-1" // the monitor with the lock screen's panel
    readonly property real opacity: 0.8
    readonly property bool wideVisualizer: false // across the whole bar, or just behind the song
    // labels, brighter when the visualizer runs behind them
    readonly property color label: wideVisualizer ? colors.subtext0 : colors.overlay1

    // `n` characters, in pixels
    function ch(n) { return Math.round(n * cell); }
    function alpha(color, a) { return Qt.rgba(color.r, color.g, color.b, a); }
    // normal, busy or critical, for a load between 0 and 1
    function load(v) { return v >= 0.9 ? colors.red : v >= 0.7 ? colors.yellow : colors.accent; }

    FontMetrics {
        id: metrics
        font.family: root.font
        font.pixelSize: root.fontSize
    }

    // The theme script rewrites this file, and the bar recolors itself.
    FileView {
        path: Quickshell.env("HOME") + "/.config/theme/generated/quickshell.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()

        // carbonfox, until the file is there
        JsonAdapter {
            id: colors
            property color base: "#161616"
            property color mantle: "#0c0c0c"
            property color crust: "#080808"
            property color surface0: "#2a2a2a"
            property color surface1: "#353535"
            property color surface2: "#525253"
            property color overlay0: "#6e6f70"
            property color overlay1: "#8a8b8d"
            property color subtext0: "#a3a5a8"
            property color text: "#f2f4f8"
            property color red: "#ee5396"
            property color peach: "#ff7eb6"
            property color yellow: "#08bdba"
            property color green: "#25be6a"
            property color teal: "#3ddbd9"
            property color blue: "#33b1ff"
            property color accent: "#78a9ff"
        }
    }
}
