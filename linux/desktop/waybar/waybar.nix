{ pkgs, config, ... }:

{
  # waybar config, deployed verbatim (portable).
  xdg.configFile = {
    "waybar/config".source = ./config;
    "waybar/style.css".source = ./style.css;
  };

  # Session service (restart policy: linux/desktop/session/session.nix). It is reloaded
  # when one of the files above changes.
  programs.waybar = {
    enable = true;
    package = config.lib.nixGL.wrap pkgs.waybar;
    systemd.enable = true;
  };
  systemd.user.services.waybar.Unit.X-Reload-Triggers = [
    "${./config}"
    "${./style.css}"
  ];

  # GUI apps are GPU-accelerated → nixGL-wrapped.
  home.packages = map config.lib.nixGL.wrap (
    with pkgs;
    [
      pavucontrol # volume on-click
      blueman # blueman-manager: bluetooth on-click
    ]
  );
}
