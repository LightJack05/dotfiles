{ pkgs, ... }:

{
  imports = [
    ../tmux/tmux.nix
    ../tmux-scripts/tmux-scripts.nix
    ../nvim/nvim.nix
    ../snx/snx.nix
    ../ssh/ssh.nix
    ../butze/butze.nix
    ./minimal.nix
    ../packages/cli.nix
  ];
}
