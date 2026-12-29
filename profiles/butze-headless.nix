{ pkgs, ... }:

{
  imports = [
    ./headless.nix
    ../apps/zsh/prompt-lime-user.nix
  ];
}
