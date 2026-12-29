import QtQuick
import Quickshell
import Quickshell.Networking
import qs.components
import qs.config
import qs.frame
import qs.services

Column {
    id: root

    property PopoutState popouts: null

    readonly property var wired: Networking.devices.values.filter(d => d.type === DeviceType.Wired && d.connected)
    readonly property WifiDevice wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var networks: (wifi?.networks.values ?? []).filter(n => n.name).sort((a, b) => b.connected - a.connected || b.known - a.known || bars(b) - bars(a) || a.name.localeCompare(b.name))

    // Network whose password is being asked for.
    property var asking: null
    property string failure: ""

    readonly property bool typing: asking !== null || Vpn.prompt !== ""

    function bars(network: WifiNetwork): int {
        return Math.min(3, Math.floor(network.signalStrength * 4));
    }

    function takesPassword(network: WifiNetwork): bool {
        return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security);
    }

    function select(network: WifiNetwork): void {
        failure = "";
        asking = null;
        if (network.connected)
            network.disconnect();
        else if (network.known || network.security === WifiSecurityType.Open || network.security === WifiSecurityType.Owe)
            network.connect();
        else if (takesPassword(network))
            asking = network;
        else
            // Enterprise networks need more than a password.
            Apps.run("nm-connection-editor");
    }

    // Keep the popout open and let it take the keyboard.
    onTypingChanged: popouts?.type(typing)
    Component.onDestruction: {
        if (typing)
            popouts?.type(false);
        if (Vpn.prompt)
            Vpn.cancel();
    }

    width: 310
    spacing: 6

    // Look for networks only while the list is on screen.
    Binding {
        target: root.wifi
        when: root.wifi !== null
        property: "scannerEnabled"
        value: true
        restoreMode: Binding.RestoreBindingOrValue
    }

    Header {
        text: Flight.active ? "Flight mode" : "Network"
        IconButton { code: 0xf0493; onClicked: Apps.run("nm-connection-editor") }
        IconButton {
            visible: Flight.available
            code: 0xf001d
            fill: Flight.active ? Theme.orange : "transparent"
            iconColor: Flight.active ? Theme.accentText : Theme.text
            onClicked: Flight.toggle()
        }
        Toggle {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.wifi !== null
            checked: Networking.wifiEnabled
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
        }
    }

    Repeater {
        model: root.wired

        Entry {
            required property var modelData
            icon: 0xf0200
            title: "Wired"
            subtitle: modelData.name
            active: true
        }
    }

    SecretField {
        id: password
        visible: root.asking !== null
        placeholder: `Password for ${root.asking?.name ?? ""}`
        onVisibleChanged: if (visible) take()
        onSubmitted: secret => {
            root.asking.connectWithPsk(secret);
            root.asking = null;
        }
        onCancelled: root.asking = null
    }
    Label {
        visible: root.failure !== ""
        width: parent.width
        leftPadding: 4
        text: root.failure
        color: Theme.red
        elide: Text.ElideRight
    }

    ListView {
        visible: Networking.wifiEnabled && count > 0
        width: parent.width
        // Half a row more than fits shows that the list goes on.
        height: Math.min(contentHeight, 6.5 * 44)
        clip: true
        spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: root.networks }

        delegate: Entry {
            id: entry

            required property WifiNetwork modelData

            width: ListView.view.width
            icon: [0xf091f, 0xf0922, 0xf0925, 0xf0928][root.bars(modelData)]
            title: modelData.name
            subtitle: modelData.state === ConnectionState.Connecting ? "Connecting…" : modelData.connected ? "Connected" : modelData.known ? "Saved" : ""
            badge: modelData.security === WifiSecurityType.Open || modelData.security === WifiSecurityType.Owe ? 0 : 0xf033e
            active: modelData.connected
            onClicked: root.select(modelData)

            Connections {
                target: entry.modelData

                function onConnectionFailed(reason: int): void {
                    root.failure = `Could not connect to ${entry.modelData.name}`;
                    if (reason === ConnectionFailReason.NoSecrets && root.takesPassword(entry.modelData))
                        root.asking = entry.modelData;
                }
            }
        }
    }

    Section { text: "VPN"; visible: Vpn.connections.length > 0 }
    Repeater {
        model: Vpn.connections

        Entry {
            required property var modelData
            readonly property bool busy: Vpn.busy === modelData.uuid
            icon: 0xf099d
            title: modelData.name
            subtitle: busy ? (modelData.active ? "Disconnecting…" : "Connecting…") : modelData.active ? "Connected" : ""
            active: modelData.active
            onClicked: busy ? Vpn.cancel() : Vpn.toggle(modelData)
        }
    }
    SecretField {
        visible: Vpn.prompt !== ""
        placeholder: Vpn.prompt
        onVisibleChanged: if (visible) take()
        onSubmitted: secret => Vpn.answer(secret)
        onCancelled: Vpn.cancel()
    }
    Label {
        visible: Vpn.error !== ""
        width: parent.width
        leftPadding: 4
        text: Vpn.error
        color: Theme.red
        elide: Text.ElideRight
    }
}
