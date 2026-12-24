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
| `macos`    | `headless` plus kitty, fonts and the GUI apps that nixpkgs builds for macOS |

On macOS, install Nix first (with flakes enabled), then run `./apply.sh macos`. Apps are copied to `~/Applications/Home Manager Apps` and fonts to `~/Library/Fonts/HomeManager`.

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
