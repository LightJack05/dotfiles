{ pkgs, ... }:

{
  imports = [
    ../apps/nvim/nvim.nix
    ../apps/snx/snx.nix
    ./minimal.nix
    ../apps/zsh/prompt-lime-user.nix
    ../packages/cli.nix
  ];
}
