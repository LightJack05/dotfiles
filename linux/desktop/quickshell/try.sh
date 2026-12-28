#!/usr/bin/env bash
# Runs the shell from this checkout, reloading on every save. Ctrl+C brings the
# installed desktop back. Needs no ./apply.sh.
set -euo pipefail

here="$(dirname "$(realpath "$0")")"
repo="$(realpath "$here/../../..")"

package="$(NIXPKGS_ALLOW_UNFREE=1 nix build --impure --no-link --print-out-paths \
    "$repo#homeConfigurations.desktop.config.programs.quickshell.package")"

# Same rule as in hyprland.lua, for sessions that don't have it yet.
hyprctl eval 'hl.layer_rule({ name = "layerrule-quickshell", blur = true, xray = true, ignore_alpha = 0.3, no_anim = true, match = { namespace = "quickshell" } })' >/dev/null
hyprctl eval 'hl.layer_rule({ name = "layerrule-quickshell-life", no_anim = true, match = { namespace = "quickshell-life" } })' >/dev/null

# The keybinds for the shell, likewise. Reloading Hyprland drops them again.
for bind in "SPACE apps" "V clipboard" "period emoji" "n notifications" "P player" "I mission-control"; do
    read -r key picker <<<"$bind"
    hyprctl eval "hl.unbind(\"SUPER + $key\"); hl.bind(\"SUPER + $key\", hl.dsp.global(\"quickshell:$picker\"))" >/dev/null
done

# The installed shell, or waybar where the shell isn't installed yet.
bar=waybar
if systemctl --user cat quickshell.service &>/dev/null; then
    bar=quickshell
fi
# Only one program can receive notifications.
services=("$bar")
if systemctl --user is-active --quiet swaync; then
    services+=(swaync)
fi
trap 'systemctl --user start "${services[@]}"; hyprctl reload >/dev/null' EXIT
systemctl --user stop "${services[@]}"
# Tools that may not be installed yet.
tools="$(nix build --no-link --print-out-paths --inputs-from "$repo" nixpkgs#libqalculate nixpkgs#wtype nixpkgs#cava)"
while read -r tool; do PATH="$tool/bin:$PATH"; done <<<"$tools"
"$package/bin/quickshell" -p "$here/shell"
