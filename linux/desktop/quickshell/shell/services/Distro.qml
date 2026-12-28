pragma Singleton

import Quickshell
import Quickshell.Io

// The logo of the distribution we run on, as a codepoint of the Nerd Font.
Singleton {
    id: root

    readonly property var logos: ({
        almalinux: 0xf31d, alpine: 0xf300, arch: 0xf303, artix: 0xf31f, cachyos: 0xf385, centos: 0xf304,
        debian: 0xf306, elementary: 0xf309, endeavouros: 0xf322, fedora: 0xf30a, garuda: 0xf337, gentoo: 0xf30d,
        guix: 0xf325, kali: 0xf327, linuxmint: 0xf30e, manjaro: 0xf312, nixos: 0xf313, nobara: 0xf380,
        opensuse: 0xf314, "opensuse-leap": 0xf37e, "opensuse-tumbleweed": 0xf37d, pop: 0xf32a, raspbian: 0xf315,
        rhel: 0xf316, rocky: 0xf32b, slackware: 0xf318, ubuntu: 0xf31b, void: 0xf32e, zorin: 0xf32f
    })

    readonly property int logo: {
        const field = name => file.text().match(new RegExp(`^${name}="?([^"\\n]*)"?$`, "m"))?.[1] ?? "";
        // Its own, or that of what it is based on, or the penguin
        const known = [field("ID"), ...field("ID_LIKE").split(" ")].find(id => logos[id]);
        return known ? logos[known] : 0xf31a;
    }

    FileView {
        id: file
        path: "/etc/os-release"
        blockLoading: true
    }
}
