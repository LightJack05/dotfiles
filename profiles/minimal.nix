{ pkgs, ... }:

{
  imports = [
    ../packages/minimal.nix
    ../apps/zsh/zsh.nix
    ../apps/git/git.nix
    ../config/home-manager.nix
  ];
}
