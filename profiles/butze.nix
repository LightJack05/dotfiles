{ pkgs, ... }:

{
  imports = [
    ../nvim/nvim.nix
    ../snx/snx.nix
    ./minimal.nix
    ../zsh/prompt-lime-user.nix
    ../packages/cli.nix
  ];
}
