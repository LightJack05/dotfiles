pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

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
    // Without caches: what programs use, what files are cached, shared memory.
    property real memoryCached: 0
    property real memoryShared: 0
    property real load: 0
    // Over 1, 5 and 15 minutes
    property var loads: [0, 0, 0]
    property real uptime: 0
    // -1 if there is no sensor
    property real temperature: -1
    property real fan: -1
    property real gpu: -1
    // Video memory in KiB
    property real videoUsed: 0
    property real videoTotal: 0
    // In GHz, the average and of every thread
    property real frequency: 0
    property var frequencies: []
    // { name, value } in °C
    property var sensors: []
    // Bytes per second
    property real download: 0
    property real upload: 0

    // The last minute
    readonly property int span: 60
    property var cpuHistory: []
    property var memoryHistory: []
    property var downloadHistory: []
    property var uploadHistory: []
    // In watts
    property var powerHistory: []

    // { pid, user, name, command, cpu in percent of one core, memory in KiB }
    property var processes: []
    // { name, state, scope, detail }, the scope is system or user
    property var services: []
    // { name, state, engine, image, status, ports }
    property var containers: []
    // { name, state, uri, cpus, memory in KiB, cpu in percent of one core }
    property var machines: []
    // { name, used, total, type, device } in KiB
    property var disks: []
    // { name, state, addresses }
    property var networks: []
    property int batteryCycles: -1
    property real machinesRead: 0
    readonly property var failed: services.filter(s => s.state === "failed")

    // What is not nominal, in words.
    readonly property var issues: {
        const found = [];
        if (failed.length)
            found.push(failed.length === 1 ? `${failed[0].name} failed` : `${failed.length} services failed`);
        for (const disk of disks) {
            if (disk.total > smallDisk && disk.used / disk.total > 0.9)
                found.push(`${disk.name} is almost full`);
        }
        if (temperature > 92)
            found.push("CPU is running hot");
        if (memory > 0.92)
            found.push("Memory is almost full");
        return found;
    }

    // Boot partitions and the like, in KiB
    readonly property real smallDisk: 4 * 1024 * 1024

    // Changes something: runs a command and tells if it failed. The key marks what
    // is busy meanwhile.
    property var busy: ({})
    property string message: ""

    function act(key: string, command: var): void {
        if (busy[key])
            return;
        busy = Object.assign({}, busy, { [key]: true });
        message = "";
        actionComponent.createObject(root, { key, command, running: true });
    }

    Component {
        id: actionComponent

        Process {
            id: action

            property string key

            stderr: StdioCollector { id: errors }
            stdout: StdioCollector {}
            onExited: code => {
                const rest = Object.assign({}, root.busy);
                delete rest[key];
                root.busy = rest;
                if (code !== 0) {
                    root.message = errors.text.trim().split("\n")[0].replace(/^error: /i, "") || `Failed with code ${code}`;
                    forget.restart();
                }
                overview.running = true;
                action.destroy();
            }
        }
    }

    Timer {
        id: forget
        interval: 8000
        onTriggered: root.message = ""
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
        const frequencies = [];
        const sensors = [];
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
                root.loads = values.slice(0, 3).map(Number);
            } else if (key === "uptime") {
                root.uptime = Number(values[0]);
            } else if (key === "temp") {
                root.temperature = Number(values[0]) / 1000;
            } else if (key === "fan") {
                root.fan = Number(values[0]);
            } else if (key === "gpu") {
                root.gpu = Number(values[0]) / 100;
                root.videoUsed = Number(values[1] ?? 0) / 1024;
                root.videoTotal = Number(values[2] ?? 0) / 1024;
            } else if (key === "freq") {
                frequencies[Number(values[0])] = Number(values[1]) / 1e6;
            } else if (key === "sensor") {
                sensors.push({ name: values.slice(1).join(" ").replace(/_/g, " "), value: Number(values[0]) / 1000 });
            } else {
                mem[key] = Number(values[0]);
            }
        }

        root.frequencies = frequencies;
        root.frequency = frequencies.length ? frequencies.reduce((a, b) => a + b, 0) / frequencies.length : 0;
        root.sensors = sensors.sort((a, b) => b.value - a.value);
        root.memoryCached = (mem.Cached ?? 0) + (mem.Buffers ?? 0) + (mem.SReclaimable ?? 0) - (mem.Shmem ?? 0);
        root.memoryShared = mem.Shmem ?? 0;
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
            root.uploadHistory = push(root.uploadHistory, root.upload);
            root.powerHistory = push(root.powerHistory, Math.abs(UPower.displayDevice.changeRate));
        }
        root.previous = now;
    }

    onActiveChanged: {
        if (!active) {
            // Old readings would show as one long average next time.
            previous = {};
            cpuHistory = memoryHistory = downloadHistory = uploadHistory = powerHistory = [];
            message = "";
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
        // Every program with its name and its command line, tab separated.
        command: ["sh", "-uc", `top -b -c -d 2 -w 512 -o %CPU | awk '
            # The first round is an average since the program started.
            /^top -/ { if (rounds++ > 1) print "---"; fflush(); next }
            rounds > 1 && $1 ~ /^[0-9]+$/ && $6 != "0" {
                file = "/proc/" $1 "/comm"; name = ""
                if ((getline name < file) <= 0) next
                close(file)
                command = $12; for (i = 13; i <= NF; i++) command = command " " $i
                printf "%s\\t%s\\t%s\\t%s\\t%s\\t%s\\n", $1, $2, $9, $6, name, command
            }'`]
        stdout: SplitParser {
            splitMarker: "---\n"
            onRead: block => {
                const scale = { m: 1024, g: 1024 * 1024, t: 1024 * 1024 * 1024 };
                // Not the tools that are measuring.
                root.processes = block.split("\n").map(line => line.split("\t")).filter(p => p.length === 6 && p[4] !== "top").map(([pid, user, cpu, memory, name, command]) => ({
                    pid,
                    user,
                    // Nix wraps programs as .name-wrapped, cut off after 15 letters.
                    name: name.startsWith(".") ? name.slice(1).replace(/-w[raped]*$/, "") : name,
                    command,
                    cpu: Number(cpu),
                    memory: parseFloat(memory) * (scale[memory.slice(-1)] ?? 1)
                }));
            }
        }
    }

    Timer {
        running: root.active
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: overview.running = true
    }

    Process {
        id: overview
        command: ["sh", Quickshell.shellPath("data/running.sh")]
        stdout: StdioCollector {
            onStreamFinished: {
                const kinds = { service: [], container: [], vm: [], disk: [], network: [], cycles: [] };
                for (const line of text.split("\n")) {
                    const [kind, ...values] = line.split("|");
                    kinds[kind]?.push(values);
                }
                const running = s => s.state === "running" ? 0 : 1;
                const failed = s => s.state === "failed" ? 0 : 1;
                const byName = (a, b) => a.name.localeCompare(b.name);
                const seconds = (Date.now() - root.machinesRead) / 1000;
                root.machinesRead = Date.now();

                root.services = kinds.service.map(([name, state, scope, detail]) => ({ name, state, scope, detail })).sort((a, b) => failed(a) - failed(b) || byName(a, b));
                root.containers = kinds.container.map(([name, state, engine, image, status, ports]) => ({
                    name, state, engine, status, ports,
                    // Images without a name only have a checksum.
                    image: /^[0-9a-f]{64}$/.test(image) ? image.slice(0, 12) : image
                })).sort((a, b) => running(a) - running(b) || byName(a, b));
                root.machines = kinds.vm.map(([name, state, uri, cpus, memory, time]) => {
                    const before = root.machines.find(m => m.name === name && m.uri === uri);
                    const cpu = before && seconds < 30 && time >= before.time ? (time - before.time) / seconds * 100 : 0;
                    return { name, state, uri, cpus, memory: Number(memory), time: Number(time), cpu };
                }).sort((a, b) => running(a) - running(b) || byName(a, b));
                root.disks = kinds.disk.map(([name, used, total, type, device]) => ({ name, type, device, used: Number(used), total: Number(total) }));
                root.networks = kinds.network.map(([name, state, addresses]) => ({ name: name.split("@")[0], state, addresses }));
                root.batteryCycles = Number(kinds.cycles[0]?.[0] ?? -1);
            }
        }
    }
}
