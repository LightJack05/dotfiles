{ pkgs, ... }:

{
  imports = [
    ./macos-minimal.nix
    ../macos/karabiner/karabiner.nix
    ../macos/keyboard-layout/keyboard-layout.nix
    ../macos/linearmouse/linearmouse.nix
    ../macos/defaults/base.nix
  ];
}
