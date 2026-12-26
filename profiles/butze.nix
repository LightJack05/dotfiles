{ pkgs, ... }:

{
  imports = [
    ../nvim/nvim.nix
    ../snx/snx.nix
    ./minimal.nix
    ../packages/cli.nix
  ];
}
