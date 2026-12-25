import QtQuick
import QtQuick.Effects
import Quickshell.Io
import Quickshell
import qs
import qs.bar
import qs.services as S

// fastfetch, with the logo from nixfetch.py: a gradient flows through the logo and
// the icons. Logo and icons are only a mask here, and the colors slide past behind
// it, which is much less work than coloring every character. Every other arm has a
// second gradient.
Item {
    id: root

    property int size: 15
    readonly property real cell: zero.advanceWidth
    readonly property int row: Math.round(metrics.height)
    readonly property int logoWidth: Math.round(43 * cell)
    readonly property int logoHeight: 20 * row
    readonly property int textX: Math.round(46 * cell)
    readonly property real duration: 6000 // one round, as in nixfetch.py
    property real t: 0 // ms since the start
    readonly property real phase: t / duration % 1

    implicitWidth: textX + Math.round(44 * cell)
    implicitHeight: Math.max(20, S.Fetch.lines.length) * row

    // Written by the theme script: a line of gradient stops for each set of arms.
    readonly property var colors: file.text().trim().split("\n").map(line => line.trim().split(/\s+/))
    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/theme/generated/logo-colors"
        blockLoading: true
    }
    FontMetrics { id: metrics; font.family: Theme.font; font.pixelSize: root.size }
    TextMetrics { id: zero; font: metrics.font; text: "0" }

    // 60 steps a second, whatever the monitor's rate. Everything that moves is hidden
    // behind the mask, and Qt doesn't redraw for hidden items, so ask it to.
    Timer {
        readonly property real started: Date.now()
        interval: 16
        running: true
        repeat: true
        onTriggered: { root.t = Date.now() - started; root.Window.window?.update(); }
    }

    component Line: T { height: root.row; font.pixelSize: root.size }

    // A strip of color across the panel. Its value grows by `across` over the logo's
    // width and by `along` over its height.
    component Slide: Item {
        id: slide
        property real across
        property real along
        property real from
        property real to
        property alias stops: strip.gradient
        readonly property real gx: across / root.logoWidth
        readonly property real gy: along / root.logoHeight
        readonly property real unit: 1 / Math.hypot(gx, gy) // pixels for a value of 1
        rotation: Math.atan2(-gx, gy) * 180 / Math.PI
        transformOrigin: Item.TopLeft
        Rectangle {
            id: strip
            x: -3000
            width: 6000
            y: slide.from * slide.unit
            height: (slide.to - slide.from) * slide.unit
        }
    }

    // One set of arms: its characters as a mask, and the colors behind them.
    component Arms: Item {
        id: arms
        property int which // 1 or 2, as in logo-arms
        readonly property var colors: root.colors[which - 1] ?? root.colors[0]
        property bool icons: false // with fastfetch's icons
        anchors.fill: parent

        // the logo with the other arms blanked out
        function only(row, y) {
            return Array.from(row).map((c, x) => (S.Fetch.arms[y]?.[x] === "2" ? 2 : 1) === which ? c : " ").join("");
        }

        Item {
            id: mask
            anchors.fill: parent
            visible: false
            layer.enabled: true
            Repeater {
                model: S.Fetch.logo
                Line {
                    required property int index
                    required property string modelData
                    y: index * root.row
                    text: arms.only(modelData, index)
                    // builds itself from the top at the start
                    opacity: root.t > index * 40 ? 1 : 0
                }
            }
            Repeater {
                model: arms.icons ? S.Fetch.lines : []
                Line {
                    required property int index
                    required property var modelData
                    x: root.textX
                    y: index * root.row
                    text: modelData.icon
                }
            }
        }
        Item {
            id: paint
            anchors.fill: parent
            visible: false
            layer.enabled: true
            clip: true
            Slide {
                across: 0.2; along: 0.55
                readonly property real start: root.phase
                from: start - 1; to: start + 1
                stops: Gradient {
                    id: flow
                    // twice around, so it can slide by one round without a seam
                    Component.onCompleted: {
                        const n = arms.colors.length, all = [];
                        for (let i = 0; i <= 2 * n; i++)
                            all.push(stop.createObject(flow, { position: i / (2 * n), color: arms.colors[i % n] }));
                        stops = all;
                    }
                }
            }
        }
        MultiEffect {
            anchors.fill: parent
            source: paint
            maskEnabled: true
            maskSource: mask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
    }
    Component { id: stop; GradientStop {} }

    Arms { which: 1; icons: true }
    Arms { which: 2 }

    Repeater {
        model: S.Fetch.lines
        Line {
            required property int index
            required property var modelData
            x: root.textX
            y: index * root.row
            width: root.width - x
            elide: Text.ElideRight
            textFormat: Text.StyledText
            text: modelData.html
        }
    }
}
