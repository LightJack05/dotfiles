import QtQuick
import qs.mission
import qs.services

DataList {
    readonly property string title: "Services"
    readonly property string note: `${System.services.length - System.failed.length} running, ${System.failed.length} failed`
    readonly property bool searchable: true

    columns: [{ title: "Owner", width: 60 }, { title: "", width: 60 }]
    actionsWidth: 262
    entries: System.services.map(Entries.service)
}
