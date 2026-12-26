{ pkgs, tmuxScripts, ... }:

let
  # tmux.conf calls the helper scripts as ~/bin/<script>/; point those at the
  # packages.
  tmuxConf = builtins.replaceStrings
    [
      "~/bin/tmux-sessionizer/"
      "~/bin/tmux-git-finder/"
      "~/bin/tmux-nix-finder/"
      "~/bin/tmux-git-cloner/"
      "~/bin/tmux-scratchpad/"
    ]
    [
      "${tmuxScripts.sessionizer}/bin/"
      "${tmuxScripts.git-finder}/bin/"
      "${tmuxScripts.nix-finder}/bin/"
      "${tmuxScripts.git-cloner}/bin/"
      "${tmuxScripts.scratchpad}/bin/"
    ]
    (builtins.readFile ./tmux.conf);
in
{
  imports = [
    ./tmux-git-cloner/tmux-git-cloner.nix
    ./tmux-git-finder/tmux-git-finder.nix
    ./tmux-kube-context/tmux-kube-context.nix
    ./tmux-nix-finder/tmux-nix-finder.nix
    ./tmux-scratchpad/tmux-scratchpad.nix
    ./tmux-sessionizer/tmux-sessionizer.nix
  ];

  xdg.configFile = {
    "tmux/tmux.conf".text = tmuxConf;
    "tmux/theme.conf".source = ./theme.conf;
  };

  home.packages = [ pkgs.tmux ];
}
