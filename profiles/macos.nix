{ pkgs, ... }:

{
  # `macos-minimal` plus the macOS configuration: a Linux-style keyboard
  # (Karabiner + the us_custom layout), LinearMouse and macOS defaults. Keeps
  # the stock macOS window manager.
  imports = [
    ./macos-minimal.nix
    ../karabiner/karabiner.nix
    ../keyboard-layout/keyboard-layout.nix
    ../linearmouse/linearmouse.nix
    ../macos-defaults/base.nix
  ];
}
