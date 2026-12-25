pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// System stats, read straight from /proc and /sys.
Singleton {
    id: root

    readonly property int interval: 2000
    readonly property int samples: 10 // history kept for the graphs, two per character

    // loads are 0..1, histories are oldest first
    property real cpu: 0
    property real gpu: 0
    property real mem: 0
    property var cpuHistory: Array(samples).fill(0)
    property var gpuHistory: Array(samples).fill(0)
    property var cores: []
    property int cpuTemp: 0
    property int gpuTemp: 0
    property bool hasGpu: false
    property real memUsed: 0 // bytes from here on
    property real memTotal: 1
    property real swapUsed: 0
    property real vramUsed: 0
    property real vramTotal: 1
    property string loadAvg: ""

    property string iface: "" // the one with the default route
    property bool wifi: iface.startsWith("wl")
    property int wifiSignal: 0
    property bool vpn: false
    property bool tailscale: false
    property real down: 0 // bytes per second
    property real up: 0
    property bool caffeine: false

    property var lastCpu: []
    property var lastNet: null

    // 1234567 -> "1.2M", always 4 characters or fewer
    function human(n) {
        const units = ["B", "K", "M", "G", "T"];
        let i = 0;
        while (n >= 999.5 && i < units.length - 1) { n /= 1024; i++; }
        return (i > 0 && n < 9.95 ? n.toFixed(1) : Math.round(n)) + units[i];
    }

    function push(list, v) { return [...list.slice(1 - samples), v]; }

    component Source: FileView {
        blockAllReads: true
        printErrors: false
        function read() { reload(); return text() ?? ""; }
    }

    Source { id: stat; path: "/proc/stat" }
    Source { id: meminfo; path: "/proc/meminfo" }
    Source { id: loadavg; path: "/proc/loadavg" }
    Source { id: netdev; path: "/proc/net/dev" }
    Source { id: route; path: "/proc/net/route" }
    Source { id: wireless; path: "/proc/net/wireless" }
    Source { id: cpuTempFile }
    Source { id: gpuTempFile }
    Source { id: gpuBusy }
    Source { id: vramFile }

    // Sensor numbers change between boots, so look them up by name. The card
    // with the most memory is the real GPU, not the one inside the CPU.
    Process {
        running: true
        command: ["sh", "-c", `
            for h in /sys/class/hwmon/hwmon*; do
                [ "$(cat $h/name)" = k10temp ] && echo "cpu $h/temp1_input"
            done
            for d in /sys/class/drm/card*/device; do
                [ -r $d/mem_info_vram_total ] && echo "$(cat $d/mem_info_vram_total) $d"
            done | sort -n | tail -n1 | while read -r total d; do
                echo "vram $total"
                echo "gpu $d"
                echo "gputemp $(ls $d/hwmon/hwmon*/temp1_input | head -n1)"
            done`]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const line of text.trim().split("\n")) {
                    const [key, value] = line.split(" ");
                    if (key === "cpu") cpuTempFile.path = value;
                    if (key === "vram") root.vramTotal = Number(value);
                    if (key === "gputemp") gpuTempFile.path = value;
                    if (key === "gpu") {
                        gpuBusy.path = value + "/gpu_busy_percent";
                        vramFile.path = value + "/mem_info_vram_used";
                        root.hasGpu = true;
                    }
                }
                root.update();
            }
        }
    }

    // The control center marks caffeine with a file.
    Process {
        id: caffeineCheck
        command: ["test", "-e", Quickshell.env("XDG_RUNTIME_DIR") + "/caffeine"]
        onExited: code => root.caffeine = code === 0
    }
    function setCaffeine(on) {
        Quickshell.execDetached([on ? "touch" : "rm", Quickshell.env("XDG_RUNTIME_DIR") + "/caffeine"]);
        caffeine = on;
    }

    function updateCpu() {
        const now = stat.read().split("\n").filter(l => /^cpu/.test(l)).map(l => {
            const t = l.trim().split(/\s+/).slice(1, 9).map(Number);
            return { idle: t[3] + t[4], total: t.reduce((a, b) => a + b, 0) };
        });
        if (lastCpu.length === now.length) {
            const loads = now.map((n, i) => {
                const total = n.total - lastCpu[i].total;
                return total > 0 ? 1 - (n.idle - lastCpu[i].idle) / total : 0;
            });
            cpu = loads[0];
            cores = loads.slice(1);
            cpuHistory = push(cpuHistory, cpu);
        }
        lastCpu = now;
        cpuTemp = Math.round(Number(cpuTempFile.read()) / 1000);
        loadAvg = loadavg.read().split(" ").slice(0, 3).join(" ");
    }

    function updateMem() {
        const kb = {};
        for (const line of meminfo.read().split("\n")) {
            const [key, value] = line.split(/:\s+/);
            kb[key] = parseInt(value) * 1024;
        }
        if (!kb.MemTotal) return;
        memTotal = kb.MemTotal;
        memUsed = kb.MemTotal - kb.MemAvailable;
        swapUsed = kb.SwapTotal - kb.SwapFree;
        mem = memUsed / memTotal;
    }

    function updateGpu() {
        if (!hasGpu) return;
        gpu = Number(gpuBusy.read()) / 100;
        gpuHistory = push(gpuHistory, gpu);
        gpuTemp = Math.round(Number(gpuTempFile.read()) / 1000);
        vramUsed = Number(vramFile.read());
    }

    function updateNet() {
        const hop = route.read().split("\n").map(l => l.split("\t")).find(f => f[1] === "00000000");
        const name = hop ? hop[0] : "";
        const now = { name: name, time: Date.now(), rx: 0, tx: 0 };
        const names = [];
        for (const line of netdev.read().split("\n").slice(2)) {
            const [dev, rest] = line.split(":");
            if (!rest) continue;
            names.push(dev.trim());
            if (dev.trim() !== name) continue;
            const f = rest.trim().split(/\s+/).map(Number);
            now.rx = f[0];
            now.tx = f[8];
        }
        const secs = lastNet ? (now.time - lastNet.time) / 1000 : 0;
        if (lastNet?.name === name && secs > 0.2) {
            down = Math.max(0, (now.rx - lastNet.rx) / secs);
            up = Math.max(0, (now.tx - lastNet.tx) / secs);
        }
        lastNet = now;
        iface = name;
        vpn = names.includes("proton");
        tailscale = names.includes("tailscale0");
        // link quality is out of 70
        const quality = wireless.read().match(/^\s*wl\S+:\s+\S+\s+([\d.]+)/m);
        wifiSignal = quality ? Math.round(Number(quality[1]) / 70 * 100) : 0;
    }

    function update() {
        updateCpu();
        updateMem();
        updateGpu();
        updateNet();
        caffeineCheck.running = true;
    }

    Timer {
        interval: root.interval
        running: true
        repeat: true
        onTriggered: root.update()
    }
}
