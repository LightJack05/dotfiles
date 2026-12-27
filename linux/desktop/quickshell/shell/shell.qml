//@ pragma UseQApplication
//@ pragma ShellId desktop
//@ pragma IconTheme Fluent-dark

import Quickshell
import qs.frame
import qs.notifications
import qs.osd
import qs.pickers

ShellRoot {
    Variants {
        model: Quickshell.screens

        Frame {}
    }

    OsdWindow {}

    PickerWindow {}

    Panel {}

    Toasts {}
}
