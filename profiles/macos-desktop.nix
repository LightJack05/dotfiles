{ pkgs, ... }:

{
  imports = [
    ./macos.nix
    ../macos/aerospace/aerospace.nix
    ../macos/sketchybar/sketchybar.nix
    ../macos/defaults/desktop.nix
    ../macos/packages/desktop.nix
  ];
}
