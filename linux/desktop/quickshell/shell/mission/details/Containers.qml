import QtQuick
import Quickshell.Io
import qs.mission
import qs.services

DataList {
    id: root

    readonly property string title: "Containers"
    readonly property string note: System.containers.length ? `${System.containers.filter(c => c.state === "running").length} of ${System.containers.length} running` : ""
    readonly property bool searchable: true

    // CPU and memory by key, which take the engine a while to find out.
    property var stats: ({})
    readonly property var engines: [...new Set(System.containers.filter(c => c.state === "running").map(c => c.engine))]

    columns: [{ title: "", width: 170 }, { title: "Memory", width: 80 }, { title: "CPU", width: 60 }]
    actionsWidth: 278
    none: "No containers"
    entries: System.containers.map(c => Entries.container(c, stats))

    Timer {
        running: root.engines.length > 0
        interval: 4000
        repeat: true
        triggeredOnStart: true
        onTriggered: usage.running = true
    }

    Process {
        id: usage
        command: ["sh", "-uc", 'for e in "$@"; do timeout 8 "$e" stats --no-stream --format "$e|{{.Name}}|{{.CPUPerc}}|{{.MemUsage}}"; done', "sh", ...root.engines]
        stdout: StdioCollector {
            onStreamFinished: {
                const stats = {};
                for (const line of text.split("\n")) {
                    const [engine, name, cpu, memory] = line.split("|");
                    if (memory)
                        stats[`c${engine}${name}`] = { cpu, memory: memory.split(" / ")[0] };
                }
                root.stats = stats;
            }
        }
    }
}
