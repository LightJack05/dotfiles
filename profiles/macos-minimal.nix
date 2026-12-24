{ pkgs, ... }:

{
  # macOS, apps only: everything from `headless` plus kitty, GUI apps and fonts.
  # Changes nothing about how macOS itself behaves (no keyboard remapping, no
  # system defaults), so it is safe on any Mac, e.g. a managed work machine.
  imports = [
    ./headless.nix
    ../kitty/kitty.nix
    ../packages/macos.nix
  ];
}
