pragma Singleton

import QtQuick
import Quickshell

// What the pointer is on, for the hint next to it.
Singleton {
    property Item owner: null
    property string text: ""
    // In the coordinates of the window
    property point position
}
