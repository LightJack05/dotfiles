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
| `macos/` | macOS only: the OmniWM desktop (`desktop/`), keyboard, system defaults, GUI packages |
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
| `macos-desktop` | `macos` plus OmniWM, which tiles the windows and draws a port of the Quickshell shell, and Shottr |

On a Mac, the `macos` and `macos-desktop` profiles are meant to be applied through [darwin-config](https://github.com/LightJack05/darwin-config), a separate nix-darwin flake that imports them from this repo (`homeModules`) and adds the system level (Nix daemon, Touch ID for sudo, firewall, Karabiner's driver). All macOS profiles also work standalone with `./apply.sh <profile>`, but without nix-darwin Karabiner's driver isn't installed. Apps are copied to `~/Applications/Home Manager Apps` and fonts to `~/Library/Fonts/HomeManager`.

#### macOS keyboard
Karabiner turns the MacBook keyboard into a PC-style layout (built-in keyboard only):

| Physical key | Acts as |
|---|---|
| fn | Command (copy/paste etc., like Ctrl on Linux); a real **Ctrl inside kitty** |
| Control | fn |
| Option | Control (everywhere) |
| Caps Lock | SUPER, like `caps:super` on Linux: Ctrl+Option+Command of the right side |
| Left Command | Option (Alt) |
| Right Command | Option (AltGr, for ä/ö/ü/ß/€ via the `US Custom` layout) |

`macos/keyboard-layout/us_custom.keylayout` is the macOS counterpart of the xkb `us_custom` layout. The Karabiner config (`macos/karabiner/karabiner.json`) is copied into place on every switch, so make changes there rather than in the Karabiner GUI.

#### macOS desktop
`macos/desktop/` is the counterpart of `linux/desktop/`: OmniWM takes the place of both Hyprland and Quickshell. The keys are the same as on Linux, see its [README](macos/desktop/omniwm/README.md) for the few differences and how to change things. It needs Apple Silicon and macOS 27.

#### Switching between the macOS profiles
Settings and copied files that the new profile no longer has are reset (`macos/cleanup/`): settings to the default of macOS, not to what they were before. Everything else you change by hand stays. Some settings only show after logging out, and permissions and the login items of other apps stay as they are. For testing like an end user, a second user account is closer to the real thing.

#### One-time manual steps on a fresh Mac
- Approve the Karabiner driver and give it Input Monitoring.
- Add the `US Custom` input source (System Settings → Keyboard → Input Sources; log out once after the first install).
- For `macos-desktop`, the permissions and settings listed in the README of the desktop.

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
