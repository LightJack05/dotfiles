{ pkgs, ... }:

{
  imports = [
    ./macos.nix
    ../macos/desktop/desktop.nix
  ];
}
