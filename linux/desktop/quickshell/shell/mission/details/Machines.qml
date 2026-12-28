import QtQuick
import qs.mission
import qs.services

DataList {
    readonly property string title: "Virtual machines"
    readonly property string note: System.machines.length ? `${System.machines.filter(m => m.state === "running").length} of ${System.machines.length} running. CPU is in percent of one thread.` : ""
    readonly property bool searchable: true

    columns: [{ title: "", width: 80 }, { title: "Processors", width: 70 }, { title: "Memory", width: 60 }, { title: "CPU", width: 60 }]
    actionsWidth: 300
    none: "No virtual machines"
    entries: System.machines.map(Entries.machine)
}
