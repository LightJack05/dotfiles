# My dotfiles

Hey, this is a my dotfiles repository. It contains configs I use every day.

## How to install this
You need home manager on your system, and then you can run the `./apply.sh` script to execute home manager and apply this config.

### Profiles
The config is split into profiles, each building on the previous one:

| Profile    | Contents |
|------------|----------|
| `minimal`  | zsh, git and a few basic CLI tools |
| `headless` | `minimal` plus tmux, nvim, ssh, snx and CLI/dev tooling |
| `desktop`  | `headless` plus Hyprland, waybar, kitty, theming and GUI apps |
| `macos`    | `headless` plus kitty, fonts, GUI apps, a Linux-style keyboard (Karabiner + `us_custom` layout), LinearMouse and macOS defaults; stock macOS window manager |
| `macos-desktop` | `macos` plus AeroSpace (tiling), SketchyBar, Raycast and Shottr: a Hyprland-like desktop |

On macOS, install Nix with the official multi-user installer, clone the repo to `~/dotfiles` (the Karabiner config is linked from there) and run `./apply.sh macos` (or `macos-desktop`). On macOS `apply.sh` runs `sudo darwin-rebuild switch`: [nix-darwin](https://github.com/nix-darwin/nix-darwin) (`darwin/configuration.nix`) manages the system level (Nix daemon, Touch ID for sudo, firewall, Karabiner's driver, power settings) and pulls in the home-manager profile, which keeps everything belonging to the user account. Apps are copied to `~/Applications/Home Manager Apps` and fonts to `~/Library/Fonts/HomeManager`. The profiles are also available as standalone `homeConfigurations` (without nix-darwin, and then without Karabiner).

#### macOS keyboard
Karabiner turns the MacBook keyboard into a PC-style layout (built-in keyboard only):

| Physical key | Acts as |
|---|---|
| fn | Command (copy/paste etc., like Ctrl on Linux); a real **Ctrl inside kitty** |
| Control | fn |
| Option, Caps Lock | window-manager modifier (Ctrl+Option+Command, "WM") |
| Left Command | Option (Alt) |
| Right Command | Option (AltGr, for ä/ö/ü/ß/€ via the `US Custom` layout) |

`keyboard-layout/us_custom.keylayout` is generated from the same definition as the xkb layout: `python3 keyboard-layout/generate.py > keyboard-layout/us_custom.keylayout`.

#### macOS desktop keybindings (AeroSpace)
Mirrors the Hyprland bindings with WM in place of SUPER. Because WM already includes Ctrl and Option, focusing a neighbouring window is **WM+Shift+hjkl/arrows** (instead of SUPER+CTRL), and workspaces 21-40 are reached through the WORKSPACE/MOVE modes (WM+w / WM+m, then Alt+number). Screenshot is WM+p. Raycast's launcher, clipboard history and emoji hotkeys (WM+Space, WM+v, WM+.) are set inside Raycast.

#### One-time manual steps on a fresh Mac
- Approve the Karabiner driver and grant permissions in System Settings → Privacy & Security (Accessibility: AeroSpace, Raycast, Karabiner; Input Monitoring: Karabiner; Screen Recording: Shottr).
- Add the `US Custom` input source (System Settings → Keyboard → Input Sources; log out once after the first install).
- Set Raycast's hotkeys, and "Require password … Immediately" under Lock Screen (for WM+\\ to lock).

On first setup, pass the profile you want to install:

```sh
./apply.sh desktop
```

The chosen profile is saved to `STATE.env` (not tracked by git), so afterwards `./apply.sh` and `./update.sh` reuse it without an argument. Pass a different profile name to switch.

## I have a problem with this repo (Copyright, Licensing, etc.)
Sorry to hear that. I'm sure we'll find a solution to it, just hit me up on Discord or open an issue.
I am perfectly happy to remove anything from this repo if it causes inconvenience for others.

## How does it look?
Like this:

<img width="1280" height="720" alt="image" src="https://github.com/LightJack05/dotfiles/raw/branch/main/screenshots/screenshot.png" />
