{ pkgs, config, ... }:

{
  xdg.configFile = {
    "waybar/config".source = ./config;
    "waybar/style.css".source = ./style.css;
  };

  programs.waybar = {
    enable = true;
    package = config.lib.nixGL.wrap pkgs.waybar;
    systemd.enable = true;
  };
  systemd.user.services.waybar.Unit.X-Reload-Triggers = [
    "${./config}"
    "${./style.css}"
  ];

  home.packages = map config.lib.nixGL.wrap (
    with pkgs;
    [
      pavucontrol # volume on-click
      blueman # blueman-manager: bluetooth on-click
    ]
  );
}
