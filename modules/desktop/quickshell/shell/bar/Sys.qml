import QtQuick
import Quickshell
import qs
import qs.services

// cpu, gpu (only while it's busy) and memory. Click for btop.
Row {
    id: root
    required property Item bar
    height: parent.height

    function pct(v) { return `${Math.round(v * 100)}%`.padStart(4); }
    function bar10(v) { const n = Math.round(v * 10); return "█".repeat(n) + "░".repeat(10 - n); }

    component Stat: Segment {
        bar: root.bar
        onClicked: Ui.launch(["kitty", "--class", "kitty-float", "-o", "remember_window_size=no",
            "-o", "initial_window_width=130c", "-o", "initial_window_height=40c", "-e", "btop"])
    }
    component Label: T { height: parent.height; color: Theme.label }
    component Value: T { height: parent.height }
    component Temp: T {
        property int degrees
        height: parent.height
        text: ` ${degrees}°`
        color: degrees >= 85 ? Theme.c.red : degrees >= 75 ? Theme.c.yellow : Theme.label
    }

    Stat {
        tipTitle: "cpu"
        tip: () => {
            const n = Stats.cores.length, rows = Math.ceil(n / 2), out = [];
            const core = i => i < n ? `${String(i).padStart(2)} ${root.bar10(Stats.cores[i])}${root.pct(Stats.cores[i])}` : "";
            for (let i = 0; i < rows; i++) out.push(`${core(i)}   ${core(i + rows)}`);
            return out.join("\n") + `\n\nload ${Stats.loadAvg}`;
        }
        Label { text: "cpu " }
        Graph { values: Stats.cpuHistory }
        Value { text: root.pct(Stats.cpu) }
        Temp { degrees: Stats.cpuTemp }
    }
    Stat {
        // Over 20% twice in a row, so a blip doesn't count. Stays for about ten
        // seconds after, so it doesn't flicker.
        visible: Stats.gpuHistory.slice(-6).some((v, i, all) => i > 0 && v > 0.2 && all[i - 1] > 0.2)
        tipTitle: "gpu"
        tip: () => `busy ${root.bar10(Stats.gpu)}${root.pct(Stats.gpu)}\nvram ${root.bar10(Stats.vramUsed / Stats.vramTotal)}`
            + ` ${Stats.human(Stats.vramUsed)} / ${Stats.human(Stats.vramTotal)}`
        Label { text: "gpu " }
        Graph { values: Stats.gpuHistory }
        Value { text: root.pct(Stats.gpu) }
        Temp { degrees: Stats.gpuTemp }
    }
    Stat {
        tipTitle: "memory"
        tip: () => `used ${Stats.human(Stats.memUsed)} / ${Stats.human(Stats.memTotal)}\nswap ${Stats.human(Stats.swapUsed)}`
        Label { text: "mem " }
        Meter { value: Stats.mem; color: Theme.load(Stats.mem) }
        Value { text: root.pct(Stats.mem) }
    }
}
