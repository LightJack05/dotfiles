{ pkgs, ... }:

{
  imports = [
    ../packages/minimal.nix
    ../zsh/zsh.nix
    ../git/git.nix
    ../config/home-manager.nix
  ];
}
