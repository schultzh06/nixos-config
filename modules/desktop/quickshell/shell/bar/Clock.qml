import QtQuick
import Quickshell
import qs

// Hover for a calendar.
Segment {
    id: root
    property bool compact: false // only the time
    readonly property var lc: Qt.locale("en_US")

    function calendar(d) {
        const first = new Date(d.getFullYear(), d.getMonth(), 1).getDay(); // 0 is Sunday
        const days = new Date(d.getFullYear(), d.getMonth() + 1, 0).getDate();
        // four characters a day, so today fits in brackets
        let out = " su  mo  tu  we  th  fr  sa \n" + "    ".repeat(first);
        for (let i = 1; i <= days; i++) {
            const n = String(i).padStart(2);
            out += i === d.getDate() ? `[${n}]` : ` ${n} `;
            if ((first + i) % 7 === 0 && i < days) out += "\n";
        }
        return out;
    }

    tipTitle: clock.date.toLocaleDateString(lc, "MMMM yyyy").toLowerCase()
    tip: () => calendar(clock.date)

    SystemClock { id: clock; precision: SystemClock.Minutes }

    T {
        height: parent.height
        visible: !root.compact
        text: clock.date.toLocaleDateString(root.lc, "ddd d MMM ").toLowerCase()
        color: Theme.label
    }
    T {
        height: parent.height
        text: clock.date.toLocaleTimeString(root.lc, "HH:mm")
        font.bold: true
    }
}
