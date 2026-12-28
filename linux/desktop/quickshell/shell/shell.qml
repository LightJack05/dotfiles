//@ pragma UseQApplication
//@ pragma ShellId desktop
//@ pragma IconTheme Fluent-dark

import Quickshell
import qs.frame
import qs.life
import qs.mission
import qs.music
import qs.notifications
import qs.osd
import qs.pickers

ShellRoot {
    Variants {
        model: Quickshell.screens

        Frame {}
    }

    Variants {
        model: Quickshell.screens

        Wave {}
    }

    Variants {
        model: Quickshell.screens

        Pulse {}
    }

    Variants {
        model: Quickshell.screens

        ShootingStar {}
    }

    Bursts {}

    Pip {}

    PlayerWindow {}

    MissionControl {}

    OsdWindow {}

    PickerWindow {}

    Panel {}

    Toasts {}
}
