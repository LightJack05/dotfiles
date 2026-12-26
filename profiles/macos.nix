{ pkgs, ... }:

{
  # `macos-minimal` plus the macOS configuration: a Linux-style keyboard
  # (Karabiner + the us_custom layout), LinearMouse and macOS defaults. Keeps
  # the stock macOS window manager.
  imports = [
    ./macos-minimal.nix
    ../macos/karabiner/karabiner.nix
    ../macos/keyboard-layout/keyboard-layout.nix
    ../macos/linearmouse/linearmouse.nix
    ../macos/defaults/base.nix
  ];
}
