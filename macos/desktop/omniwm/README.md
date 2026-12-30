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
3. System Settings → Lock Screen: turn the display off after 10 minutes and require the password immediately. On Linux, hypridle does this.
4. Put pictures into `~/Wallpapers` for `SUPER+O, w, r`.

## How the shell works
OmniWM calls `render` in `shell/desktop/widgets/desktop/init.luau`, which returns a tree of boxes and texts for a whole screen. It runs again when something it read from `ctx.data` changes, or something in `ctx.state`. OmniWM compares the trees and animates the differences: an element with the same `key` and an `animate` moves to its new place, `appear` and `exit` are for coming and going. So nothing here runs per frame.

| In `shell/desktop/lib/` | Contents |
|------|----------|
| `theme.luau` | Every color, size and spring |
| `kit.luau` | Building blocks: labels, buttons, sliders, rows |
| `frame.luau` | The glass: the border, and the boxes that grow out of it |
| `bar/` | The bar and its workspaces |
| `popouts/`, `popout-state.luau` | What opens below the bar, and when it opens and closes |
| `panels/` | Player, notifications, Mission Control and emoji picker. With the keys, each is a key mode of `init.luau` |
| `open-panel.luau` | Which panel is open |
| `osd.luau` | Volume, brightness and track for a moment |
| `quick.luau`, `saved.luau` | The tiles, and what stays switched on or off |
| `pip/` | Pip: `behavior` (what it does), `body` and `bubble` (looks), `touch`, `knock` and `game` (what it reacts to) |
| `orbit.luau`, `life.luau` | The planet in Mission Control, and the lights around the frame |
| `look.luau`, `calculator.luau` | The launcher, which OmniWM draws |
| `data/` | Generated lists: emojis and Pip's lines |

To add something to the bar, add it to `modules` in `bar/bar.luau` and its popout to `popouts/` and the list in `widgets/desktop/init.luau`. A new panel also needs a key mode in the `init.luau` of this directory. `init.luau` talks to the shell with `tell`, which ends up in `trigger`.

**Power.** The values that `render` reads decide what OmniWM measures, so read them only where they are shown. Reading `ctx.data.seconds`, or calling `os.time` or `os.date`, makes it run every second. The clock does; in Low Power Mode it shows no seconds and runs once a minute. Processor, memory and sensors are only measured while Mission Control is open. The glass blurs the whole screen only while something is open, see `frame.blurs`.

## Differences to Linux
**Keys.** SUPER is Caps Lock, and Alt, Ctrl and Shift combine with it like on Linux.
- Screenshot is Print (F13) or `SUPER+SHIFT+P`, as MacBooks have no Print key.
- `SUPER+X` opens the Digital Color Meter.
- Other keys don't leave a mode, only Escape does. In WORKSPACE, Shift moves windows to 1 to 10 only; MOVE reaches all 40.
- `SUPER+O, b, r` restarts OmniWM, shell included.

**Windows.** SUPER and the left mouse button move a window only from OmniWM 0.9.6 on. Until nixpkgs has it, use Ctrl+Command. OmniWM animates windows, but without the bounce. Special workspaces are scratchpads: their windows float, and OmniWM forgets them when it restarts. Workspaces belong to a screen: 1 to 20 to the main one, 21 to 40 to a second one.

**Shell.**
- In every key mode, also in the panels opened with a key, OmniWM shows its own list of the keys at the lower edge. There is no setting for it.
- Buttons can't run anything from `init.luau`. So the next wallpaper only has its keys, `SUPER+O, w, r`, and an empty special workspace has to be started with its key. Escape closes the notifications only if a key opened them; a click next to them always does.
- The sound popout can't choose a microphone. The tray shows the apps listed in `settings.luau`.
- macOS keeps its own notification banners, lock screen, and switches for Wi-Fi, Bluetooth, Focus and the power mode. The shell shows their state and opens the settings. The buttons of a notification are only on the banner.
- There is no state of a VPN, and no flight mode.
- The popout of a workspace lists its windows, with a live preview of the one below the pointer, instead of a picture of all.
- The launcher and the clipboard history are OmniWM's, in the colors of the shell. `= 2 * 21` calculates, but without the units of qalc.
- The emoji picker copies, it can't type.
- Mission Control has no details, services, containers or machines.
- Pip visits the borders and the panels like on Linux, but OmniWM doesn't tell where the pointer is: it looks around by itself, and scrolling over it strokes it. It gives no tips. Knock on the left, right or lower edge of the screen. At the lower one the Dock comes along, and the upper one belongs to the menu bar.
- The moons in Mission Control move from place to place four times a second, with OmniWM filling in the way, instead of with every frame.
- The music wave and the shooting stars are missing. The lights run at the start and when the power supply comes or goes, not for notifications.
- Firefox keeps its own look.
