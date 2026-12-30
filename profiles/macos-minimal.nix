{ pkgs, ... }:

{
  # macOS, apps only: everything from `headless` plus kitty, GUI apps and fonts.
  # Changes nothing about how macOS itself behaves (no keyboard remapping, no
  # system defaults), so it is safe on any Mac, e.g. a managed work machine.
  # Coming from one of the bigger profiles, cleanup.nix resets what those changed.
  imports = [
    ./headless.nix
    ../apps/kitty/kitty.nix
    ../macos/packages/gui.nix
    ../macos/cleanup/cleanup.nix
  ];
}
