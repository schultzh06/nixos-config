import QtQuick
import qs
import qs.services

// ▂▅▇▃▁ cava in block glyphs, bass in the middle. `progress` (0 to 1) of it is
// in the accent color, from the left. In silence it's a flat line.
Item {
    id: root

    property real progress: 0
    property color done: Theme.alpha(Theme.c.accent, 0.35) // light enough to read text on
    property color rest: Theme.c.surface1
    readonly property int cells: Math.ceil(width / Theme.cell)
    readonly property string bars: {
        if (!visible) return "";
        const levels = Cava.levels;
        if (levels.length === 0) return "▁".repeat(cells);
        let out = "";
        for (let i = 0; i < cells; i++) {
            // blends neighbors, so few levels make a smooth wave over many cells
            const at = i / Math.max(1, cells - 1) * (levels.length - 1), k = Math.floor(at);
            const level = levels[k] + ((levels[k + 1] ?? levels[k]) - levels[k]) * (at - k);
            out += "▁▂▃▄▅▆▇█"[Math.round(level / 10)];
        }
        return out;
    }

    clip: true

    // glyphs stretched to the height of the bar
    component Bars: T {
        text: root.bars
        transform: Scale { yScale: root.height / Math.max(1, implicitHeight) }
    }

    Bars { color: root.rest }
    Item {
        width: root.width * root.progress
        height: parent.height
        clip: true
        Bars { color: root.done }
    }
}
