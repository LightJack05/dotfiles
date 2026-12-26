{ pkgs, ... }:

{
  imports = [
    ../apps/tmux/tmux.nix
    ../apps/tmux-scripts/tmux-scripts.nix
    ../apps/nvim/nvim.nix
    ../apps/snx/snx.nix
    ../apps/ssh/ssh.nix
    ../apps/butze/butze.nix
    ./minimal.nix
    ../packages/cli.nix
  ];
}
