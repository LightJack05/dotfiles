{ pkgs, lib, config, ... }:

{
  # Notification daemon, run as a session service (restart policy:
  # linux/desktop/session/session.nix). swaync.json is deployed as
  # ~/.config/swaync/config.json; the service restarts when a file changes.
  services.swaync = {
    enable = true;
    # GPU-accelerated → nixGL-wrapped.
    package = config.lib.nixGL.wrap pkgs.swaynotificationcenter;
    settings = lib.importJSON ./swaync.json;
    style = ./style.css;
  };
}
