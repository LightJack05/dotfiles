{ pkgs, ... }:

{
  # `macos` plus a Hyprland-like desktop: AeroSpace (tiling), SketchyBar (bar),
  # Raycast (launcher) and Shottr (screenshots).
  imports = [
    ./macos.nix
    ../aerospace/aerospace.nix
    ../sketchybar/sketchybar.nix
    ../macos-defaults/desktop.nix
    ../packages/macos-desktop.nix
  ];
}
