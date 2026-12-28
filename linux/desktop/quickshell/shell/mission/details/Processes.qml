import QtQuick
import qs.mission
import qs.services

DataList {
    readonly property string title: "Processes"
    readonly property string note: `${System.processes.length} programs. CPU is in percent of one thread.`
    readonly property bool searchable: true

    columns: [{ title: "PID", width: 70 }, { title: "Memory", width: 70 }, { title: "CPU", width: 70 }]
    actionsWidth: 170
    none: "Measuring…"
    entries: System.processes.map(Entries.process)
}
