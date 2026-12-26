{ pkgs, ... }:

{
  # `macos` plus a Hyprland-like desktop: AeroSpace (tiling), SketchyBar (bar),
  # Raycast (launcher) and Shottr (screenshots).
  imports = [
    ./macos.nix
    ../macos/aerospace/aerospace.nix
    ../macos/sketchybar/sketchybar.nix
    ../macos/defaults/desktop.nix
    ../macos/packages/desktop.nix
  ];
}
