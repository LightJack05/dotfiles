# My dotfiles

Hey, this is a my dotfiles repository. It contains configs I use every day.

## How to install this
You need home manager on your system, and then you can run the `./apply.sh` script to execute home manager and apply this config.

### Layout
| Directory | Contents |
|-----------|----------|
| `profiles/` | Entry points that combine the modules below |
| `apps/` | Apps configured the same way on Linux and macOS (zsh, nvim, tmux, kitty, ...) |
| `linux/` | Linux only: the Hyprland desktop session (`desktop/`) and GUI packages (`packages/`) |
| `macos/` | macOS only: AeroSpace, SketchyBar, keyboard, system defaults, GUI packages |
| `packages/` | CLI packages shared by both platforms |
| `config/` | Base home-manager settings |
| `root/` | System files copied to `/` by `setup-full.sh` (Linux) |
| `util/` | Extras that are not deployed automatically (EasyEffects presets, pam, udev, kind) |

### Profiles
The config is split into profiles, each building on the previous one:

| Profile    | Contents |
|------------|----------|
| `minimal`  | zsh, git and a few basic CLI tools |
| `headless` | `minimal` plus tmux, nvim, ssh, snx and CLI/dev tooling |
| `desktop`  | `headless` plus Hyprland, quickshell, kitty, theming and GUI apps |
| `macos-minimal` | `headless` plus kitty, GUI apps and fonts; changes nothing about macOS itself |
| `macos`    | `macos-minimal` plus a Linux-style keyboard (Karabiner + `us_custom` layout), LinearMouse and macOS defaults; stock macOS window manager |
| `macos-desktop` | `macos` plus AeroSpace (tiling), SketchyBar, Raycast and Shottr: a Hyprland-like desktop |

On a Mac, the `macos` and `macos-desktop` profiles are meant to be applied through [darwin-config](https://github.com/LightJack05/darwin-config), a separate nix-darwin flake that imports them from this repo (`homeModules`) and adds the system level (Nix daemon, Touch ID for sudo, firewall, Karabiner's driver). All macOS profiles also work standalone with `./apply.sh <profile>`, but without nix-darwin Karabiner's driver isn't installed. Apps are copied to `~/Applications/Home Manager Apps` and fonts to `~/Library/Fonts/HomeManager`.

#### macOS keyboard
Karabiner turns the MacBook keyboard into a PC-style layout (built-in keyboard only):

| Physical key | Acts as |
|---|---|
| fn | Command (copy/paste etc., like Ctrl on Linux); a real **Ctrl inside kitty** |
| Control | fn |
| Option | Control (everywhere) |
| Caps Lock | window-manager modifier (Ctrl+Option+Command, "WM"), like `caps:super` on Linux |
| Left Command | Option (Alt) |
| Right Command | Option (AltGr, for ä/ö/ü/ß/€ via the `US Custom` layout) |

`macos/keyboard-layout/us_custom.keylayout` is the macOS counterpart of the xkb `us_custom` layout. The Karabiner config (`macos/karabiner/karabiner.json`) is copied into place on every switch, so make changes there rather than in the Karabiner GUI.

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
