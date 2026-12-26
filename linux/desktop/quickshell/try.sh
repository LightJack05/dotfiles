#!/usr/bin/env bash
# Runs the shell from this checkout in place of waybar, reloading on every save.
# Ctrl+C brings waybar back. Needs no ./apply.sh.
set -euo pipefail

here="$(dirname "$(realpath "$0")")"
repo="$(realpath "$here/../../..")"

package="$(NIXPKGS_ALLOW_UNFREE=1 nix build --impure --no-link --print-out-paths \
    "$repo#homeConfigurations.desktop.config.programs.quickshell.package")"

# Same rule as in hyprland.lua, for sessions that don't have it yet.
hyprctl eval 'hl.layer_rule({ name = "layerrule-quickshell", blur = true, ignore_alpha = 0, no_anim = true, match = { namespace = "quickshell" } })' >/dev/null

trap 'systemctl --user start waybar' EXIT
systemctl --user stop waybar
"$package/bin/quickshell" -p "$here/shell"
