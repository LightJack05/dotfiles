{ pkgs, ... }:

{
  imports = [
    ../apps/kitty/kitty.nix
    ../linux/desktop/desktop.nix
    ./headless.nix
    ../linux/packages/gui.nix
    ../linux/packages/desktop.nix
  ];
}
