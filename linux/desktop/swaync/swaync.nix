{ pkgs, lib, config, ... }:

{
  services.swaync = {
    enable = true;
    package = config.lib.nixGL.wrap pkgs.swaynotificationcenter;
    settings = lib.importJSON ./swaync.json;
    style = ./style.css;
  };
}
