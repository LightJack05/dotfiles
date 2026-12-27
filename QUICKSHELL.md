# Quickshell plan

This is the plan on how to replace my current desktop UI with quickshell.
It consists of segments, with an overarching design philosophy.

## Parts

### Bar

The bar contains segments left, center and right. When hovering over them, they may pop out with additional settings, or exposing settings in the first place.

#### Left

- Workspaces with names, like my waybar workspaces module right now. 
    - On hover, it should expand a popout window below, showing the app icons of the windows on the workspace.
    - Later, once the core is built: real previews of the workspace.

#### Center

- My Hyprland modes (as the waybar does right now)

#### Right

- System tray
- Music controls (only shown when something is playing), showing title and a slight bleeding of color of the track's thumbnail into it.
    - On hover, it pops out a music control panel, with player controls, and a thumbnail of the playing track.
- Volume with percent
    - On hover, it should popout both a volume slider and an audio device selection
- Network (replaces nm-applet), showing the connection type and Wi-Fi signal strength
    - Pops out Wi-Fi networks, VPN connections, wired state, etc.
- Bluetooth controls (only shown if bluetooth is physically present)
    - Pops out the already paired devices for quick connecting and disconnecting
    - Pairing with a PIN is done in bluetui, which can be opened from the popout
- Brightness controls (only shown if devices are available that have screen brightness controls)
    - Pops out a brightness slider
- Battery state + Power mode icon
    - Pops out a list of available profiles to select from, and shows the estimate for power remaining
- Combined clock and date
    - Pops out a calendar overview with weekdays etc.
- Notification icon + quicksettings (shows unread notifications)
    - Opens a slide-in panel from the right that shows quick settings at the top and notifications below that.

### Launcher

- Launcher from the center of the screen for
    - default: applications (dmenu)
    - = : calculations

### Clipboard history

- Pops in as an overlay from some screen edge, we'll figure out which one, and shows my cliphist fuzzy-searchable
- Includes images, shown as thumbnails

### Emoji picker

- Same design as clipboard history, just probably from another position. Also fuzzy-searchable

### Ephemeral elements

Things that show up by themselves and disappear again after a short time. They grow out of the border like the popins. Positioning, timing and other details are decided once everything is in place.

- Notification toasts
- Volume slider when the volume changes (including mute)
- Brightness slider when the brightness changes

They never take keyboard focus.

## Design

- Animations: Not too jarring, but fun, bouncy animations. Keep them somewhat fast, so they don't slow usage down.
- Colors: Dark, no flash-bangs, but friendly. No #FF0000, but don't stick to pastels too much.
- Border around the screen: Draw a thin border around the screen, but don't encroach on applications too much. It serves as the source for all popins.
- Popins: Popins open from the edges of the screen, they expand the border and connect to it
- Corners: Use a medium corner radius, a bit wider than what I'm currently using on waybar
- Speed: Make the interface be snappy, no waiting for things to load if possible. Make things lazy-load if they may take longer.
- Transparency: Make use of Hyprland's frosted glass look, and make things partially transparent. Maintain enough opaqueness so it is easily readable.
