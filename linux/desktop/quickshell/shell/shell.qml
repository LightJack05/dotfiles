//@ pragma UseQApplication
//@ pragma ShellId desktop
//@ pragma IconTheme Fluent-dark

import Quickshell
import qs.frame
import qs.osd

ShellRoot {
    Variants {
        model: Quickshell.screens

        Frame {}
    }

    OsdWindow {}
}
