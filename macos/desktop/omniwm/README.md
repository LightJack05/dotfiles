# The desktop on macOS

[OmniWM](https://omniwm.app) tiles the windows and draws the shell. This is a port of the Linux desktop, and it was written without a Mac: everything below was checked with OmniWM's own script engine on Linux, but nothing has run on macOS yet.

| File | Contents | On Linux |
|------|----------|----------|
| `settings.luau` | Layout, gaps, focus, workspaces, window rules | `hyprland.lua` |
| `init.luau` | Keys, modes, special workspaces, what starts where | `keymaps/`, `workspace-rules.lua` |
| `shell/desktop/` | The shell: `widgets/desktop` is the root, the parts are in `lib/` | `quickshell/shell/` |
| `omniwm.nix` | Links all of it and adds fonts and the paths of programs | `hypr.nix`, `quickshell.nix` |

The files are links into the Nix store. OmniWM's settings window can't change them, so edit them here and switch. Run `./check.sh` before, also on Linux: it finds settings and properties that OmniWM doesn't know. OmniWM rejects the whole of `settings.luau` for a single unknown one. `./check.sh 0.9.7` checks against another version than the one in `flake.lock`.

## First start
1. System Settings → Privacy & Security:
   - Accessibility and Input Monitoring for OmniWM. It needs both. Since macOS 27.3, the first may be called System & App Protection Override.
   - Screen Recording for OmniWM (sliding between workspaces, previews) and Shottr.
   - Full Disk Access for OmniWM, if the shell should show notifications and take icons from the menu bar.
   - Location and Bluetooth: the popouts ask for them. System Audio Recording: for the bars behind the player.
2. Log out and in again: "Displays have separate Spaces" has to be on, and the defaults switch it on.
3. Put pictures into `~/Wallpapers` for the button and `SUPER+O, w, r`.

## Differences to Linux
**Keys.** SUPER is Caps Lock, and Alt, Ctrl and Shift combine with it like on Linux.
- Screenshot is Print (F13) or `SUPER+SHIFT+P`, as MacBooks have no Print key.
- `SUPER+X` opens the Digital Color Meter.
- Other keys don't leave a mode, only Escape does. In WORKSPACE, Shift moves windows to 1 to 10 only; MOVE reaches all 40.
- `SUPER+O, b, r` restarts OmniWM, shell included.

**Windows.** OmniWM animates them, but without the bounce. Special workspaces are scratchpads: their windows float, and OmniWM forgets them when it restarts. Workspaces belong to a screen: 1 to 20 to the main one, 21 to 40 to a second one.

**Shell.**
- macOS keeps its own notification banners, lock screen, and switches for Wi-Fi, Bluetooth, Focus and the power mode. The shell shows their state and opens the settings.
- The launcher and the clipboard history are OmniWM's, in the colors of the shell. `= 2 * 21` calculates, but without the units of qalc.
- The emoji picker copies, it can't type.
- Mission Control has no details, services, containers or machines.
- Pip visits the borders and the panels like on Linux, but OmniWM doesn't tell where the pointer is: it looks around by itself, and scrolling over it strokes it. It gives no tips. Knock on the left, right or lower edge of the screen. At the lower one the Dock comes along, and the upper one belongs to the menu bar.
- The moons in Mission Control move from place to place four times a second, with OmniWM filling in the way, instead of with every frame.
- The music wave and the shooting stars are missing. The lights run at the start and when the power supply comes or goes, not for notifications.
- Firefox keeps its own look.
