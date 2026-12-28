pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Load and state of the machine. Only collected while somebody watches.
Singleton {
    id: root

    property int watchers: 0
    readonly property bool active: watchers > 0

    property string model: ""
    // All loads are from 0 to 1.
    property real cpu: 0
    property var cores: []
    property real memory: 0
    // In KiB
    property real memoryTotal: 0
    property real memoryUsed: 0
    property real swapTotal: 0
    property real swapUsed: 0
    property real load: 0
    property real uptime: 0
    // -1 if there is no sensor
    property real temperature: -1
    property real fan: -1
    property real gpu: -1
    property real frequency: 0
    // Bytes per second
    property real download: 0
    property real upload: 0

    // The last minute
    readonly property int span: 60
    property var cpuHistory: []
    property var memoryHistory: []
    property var downloadHistory: []

    // { pid, name, cpu in percent of one core, memory }
    property var processes: []
    // { name, state, detail }
    property var services: []
    property var containers: []
    property var machines: []
    // { name, used, total } in KiB
    property var disks: []
    readonly property var failed: services.filter(s => s.state === "failed")

    // What is not nominal, in words.
    readonly property var issues: {
        const found = [];
        if (failed.length)
            found.push(failed.length === 1 ? `${failed[0].name} failed` : `${failed.length} services failed`);
        for (const disk of disks) {
            if (disk.used / disk.total > 0.9)
                found.push(`${disk.name} is almost full`);
        }
        if (temperature > 92)
            found.push("CPU is running hot");
        if (memory > 0.92)
            found.push("Memory is almost full");
        return found;
    }

    function size(kib: real): string {
        const units = ["K", "M", "G", "T"];
        let i = 0;
        while (kib >= 1000 && i < units.length - 1) {
            kib /= 1024;
            i++;
        }
        return `${kib < 10 && i > 0 ? kib.toFixed(1) : Math.round(kib)}${units[i]}`;
    }

    property var previous: ({})

    function push(history: var, value: real): var {
        return [...history.slice(1 - span), value];
    }

    function read(block: string): void {
        const now = { cores: [], rx: 0, tx: 0, time: Date.now() };
        const mem = {};
        for (const line of block.split("\n")) {
            const [key, ...values] = line.split(" ").filter(v => v !== "");
            if (!key)
                continue;
            if (key.startsWith("cpu")) {
                const ticks = values.map(Number);
                const total = ticks.slice(0, 8).reduce((a, b) => a + b, 0);
                const entry = { total, idle: ticks[3] + ticks[4] };
                if (key === "cpu")
                    now.all = entry;
                else
                    now.cores.push(entry);
            } else if (key === "net") {
                now.rx += Number(values[0]);
                now.tx += Number(values[1]);
            } else if (key === "model") {
                root.model = values.join(" ").replace(/\((R|TM)\)/g, "").replace(/ (w\/|with|@) .*$/, "").replace(/ \d+-Core Processor/, "");
            } else if (key === "load") {
                root.load = Number(values[0]);
            } else if (key === "uptime") {
                root.uptime = Number(values[0]);
            } else if (key === "temp") {
                root.temperature = Number(values[0]) / 1000;
            } else if (key === "fan") {
                root.fan = Number(values[0]);
            } else if (key === "gpu") {
                root.gpu = Number(values[0]) / 100;
            } else if (key === "freq") {
                root.frequency = Number(values[0]) / 1e6;
            } else {
                mem[key] = Number(values[0]);
            }
        }

        root.memoryTotal = mem.MemTotal ?? 0;
        root.memoryUsed = root.memoryTotal - (mem.MemAvailable ?? 0);
        root.memory = root.memoryTotal ? root.memoryUsed / root.memoryTotal : 0;
        root.swapTotal = mem.SwapTotal ?? 0;
        root.swapUsed = root.swapTotal - (mem.SwapFree ?? 0);

        const before = root.previous;
        if (before.all) {
            const busy = (a, b) => b.total > a.total ? 1 - (b.idle - a.idle) / (b.total - a.total) : 0;
            const seconds = Math.max(0.2, (now.time - before.time) / 1000);
            root.cpu = busy(before.all, now.all);
            root.cores = now.cores.map((core, i) => before.cores[i] ? busy(before.cores[i], core) : 0);
            root.download = Math.max(0, now.rx - before.rx) / seconds;
            root.upload = Math.max(0, now.tx - before.tx) / seconds;
            root.cpuHistory = push(root.cpuHistory, root.cpu);
            root.memoryHistory = push(root.memoryHistory, root.memory);
            root.downloadHistory = push(root.downloadHistory, root.download);
        }
        root.previous = now;
    }

    onActiveChanged: {
        if (!active) {
            // Old readings would show as one long average next time.
            previous = {};
            cpuHistory = memoryHistory = downloadHistory = [];
        }
    }

    Process {
        running: root.active
        command: ["sh", Quickshell.shellPath("data/system.sh")]
        stdout: SplitParser {
            splitMarker: "---\n"
            onRead: block => root.read(block)
        }
    }

    // top measures the load between two readings, unlike ps.
    Process {
        running: root.active
        environment: ({ LC_ALL: "C" })
        command: ["sh", "-uc", `top -b -d 2 -w 200 -o %CPU | awk '
            $1 == "PID" { n = 0; blocks++; if (blocks > 1) print "---"; next }
            $1 ~ /^[0-9]+$/ && n++ < 12 {
                name = $12; for (i = 13; i <= NF; i++) name = name " " $i
                print $1 "|" $9 "|" $6 "|" name; fflush()
            }'`]
        stdout: SplitParser {
            splitMarker: "---\n"
            onRead: block => {
                // Not the tools that are measuring.
                root.processes = block.trim().split("\n").map(line => line.split("|")).filter(p => p.length === 4 && p[3] !== "top").map(([pid, cpu, memory, name]) => ({
                    pid,
                    // Nix wraps programs as .name-wrapped, cut off after 15 letters.
                    name: name.startsWith(".") ? name.slice(1).replace(/-w[raped]*$/, "") : name,
                    cpu: Number(cpu),
                    memory: /[a-z]$/.test(memory) ? memory.toUpperCase() : root.size(Number(memory))
                }));
            }
        }
    }

    Timer {
        running: root.active
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: running.running = true
    }

    Process {
        id: running
        command: ["sh", Quickshell.shellPath("data/running.sh")]
        stdout: StdioCollector {
            onStreamFinished: {
                const kinds = { service: [], container: [], vm: [], disk: [] };
                for (const line of text.split("\n")) {
                    const [kind, name, state, detail] = line.split("|");
                    kinds[kind]?.push({ name, state, detail });
                }
                const running = s => s.state === "running" ? 0 : 1;
                root.services = kinds.service.sort((a, b) => (a.state === "failed" ? 0 : 1) - (b.state === "failed" ? 0 : 1) || a.name.localeCompare(b.name));
                root.containers = kinds.container.sort((a, b) => running(a) - running(b) || a.name.localeCompare(b.name));
                root.machines = kinds.vm.sort((a, b) => running(a) - running(b) || a.name.localeCompare(b.name));
                // Boot partitions are too small to matter.
                root.disks = kinds.disk.map(d => ({ name: d.name, used: Number(d.state), total: Number(d.detail) })).filter(d => d.total > 4 * 1024 * 1024);
            }
        }
    }
}
