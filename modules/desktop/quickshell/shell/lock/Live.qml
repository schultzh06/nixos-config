import QtQuick
import qs
import qs.bar
import qs.services

// cpu, gpu, memory and network, updated every two seconds
Column {
    id: root
    property int cells: 24 // of the graphs
    property int most: 80 // samples are kept for this many
    readonly property int row: Math.round(Theme.fontSize * 1.6)

    Component.onCompleted: Stats.samples = 2 * most

    function pct(v) { return `${Math.round(v * 100)}%`.padStart(5); }
    // the newest samples that fit, padded so a new graph fills in from the right
    function wide(list) {
        const shown = list.slice(-2 * cells);
        return [...Array(2 * cells - shown.length).fill(0), ...shown];
    }

    component Stat: Row {
        property string name
        height: root.row
        T { height: parent.height; width: Theme.ch(5); text: parent.name; color: Theme.c.subtext0 }
    }
    component Value: T { height: parent.height }
    component Note: T { height: parent.height; color: Theme.c.subtext0 }

    Stat {
        name: "cpu"
        Graph { values: root.wide(Stats.cpuHistory) }
        Value { text: root.pct(Stats.cpu) }
        Note { text: `  ${Stats.cpuTemp}°` }
    }
    Stat {
        name: "gpu"
        visible: Stats.hasGpu
        Graph { values: root.wide(Stats.gpuHistory) }
        Value { text: root.pct(Stats.gpu) }
        Note { text: `  ${Stats.gpuTemp}°` }
    }
    Stat {
        name: "mem"
        Meter { cells: root.cells; value: Stats.mem; color: Theme.load(Stats.mem) }
        Value { text: root.pct(Stats.mem) }
        Note { text: `  ${Stats.human(Stats.memUsed)}` }
    }
    Stat {
        name: "net"
        Note { text: "↓ "; color: Theme.c.green }
        Value { text: Stats.human(Stats.down).padEnd(6) }
        Note { text: "↑ "; color: Theme.c.red }
        Value { text: Stats.human(Stats.up).padEnd(6) }
        Note { text: Stats.iface }
    }
}
