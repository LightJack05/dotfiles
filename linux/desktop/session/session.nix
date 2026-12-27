{ lib, ... }:

{
  # Shared settings of the session services, which are declared in their own
  # modules. Hyprland starts and stops graphical-session.target itself.
  #
  # The polkit agent and xdg-desktop-portal-hyprland come from the OS, because
  # they need system integration.
  systemd.user.services =
    lib.genAttrs
      [
        "cliphist"
        "cliphist-images"
        "easyeffects"
        "hypridle"
        "hyprmonitormanager"
        "hyprpaper"
        "quickshell"
      ]
      (_: {
        # Always restart, also on a clean exit: apps exit that way when the
        # compositor goes away. Stopping the session still stops them. Give up
        # after 5 starts within a minute, so a broken config can't loop.
        Unit = {
          StartLimitIntervalSec = 60;
          StartLimitBurst = 5;
        };
        Service = {
          Restart = lib.mkForce "always";
          RestartSec = lib.mkForce 2;
        };
      });
}
