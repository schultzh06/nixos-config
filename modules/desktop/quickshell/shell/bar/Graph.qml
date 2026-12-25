import QtQuick
import qs

// A btop-style graph in braille: two samples per character, four levels each.
T {
    property var values: []

    function dots(v, bits) {
        const level = Math.max(1, Math.min(4, Math.ceil(v * 4)));
        return bits.slice(0, level).reduce((a, b) => a | b, 0);
    }
    text: {
        let out = "";
        for (let i = 0; i + 1 < values.length; i += 2)
            out += String.fromCharCode(0x2800
                | dots(values[i], [0x40, 0x04, 0x02, 0x01])
                | dots(values[i + 1], [0x80, 0x20, 0x10, 0x08]));
        return out;
    }
    height: parent.height
    color: Theme.load(values[values.length - 1] ?? 0)
}
