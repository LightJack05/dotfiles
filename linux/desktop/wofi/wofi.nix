{ pkgs, config, ... }:

{
  xdg.configFile."wofi/style.css".source = ./style.css;

  home.packages = [
    (config.lib.nixGL.wrap pkgs.wofi)
    pkgs.wofi-emoji
  ];
}
