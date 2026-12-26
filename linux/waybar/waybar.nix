{ pkgs, config, ... }:

{
  # waybar config, deployed verbatim (portable).
  xdg.configFile = {
    "waybar/config".source = ./config;
    "waybar/style.css".source = ./style.css;
  };

  # GUI apps are GPU-accelerated → nixGL-wrapped.
  home.packages = map config.lib.nixGL.wrap (
    with pkgs;
    [
      waybar
      pavucontrol # volume on-click
      blueman # blueman-manager: bluetooth on-click
    ]
  );
}
