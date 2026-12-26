{ ... }:

{
  xdg.configFile = {
    "tmux-sessionizer/tmux-sessionizer-dir.conf".source = ./tmux-sessionizer-dir.conf;
    "tmux-sessionizer/tmux-sessionizer-source.conf".source = ./tmux-sessionizer-source.conf;
    "tmux-sessionizer/tmux-sessionizer-global.conf".source = ./tmux-sessionizer-global.conf;
  };
}
