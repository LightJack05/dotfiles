{ lib, ... }:

{
  # Background parts of the desktop run as systemd user services bound to
  # graphical-session.target, which Hyprland starts (after importing its
  # environment) and stops itself. Each service is declared in its app's module;
  # this file holds what they share.
  #
  #   journalctl --user -u waybar        logs of one service
  #   systemctl --user restart waybar    restart it
  #
  # The polkit agent and xdg-desktop-portal-hyprland come from the OS, because
  # they need system integration.
  systemd.user.services =
    lib.recursiveUpdate
      (lib.genAttrs
        [
          "cliphist"
          "easyeffects"
          "hypridle"
          "hyprmonitormanager"
          "hyprpaper"
          "network-manager-applet"
          "swaync"
          "waybar"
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
        })
      )
      {
        # The system's nm-applet rather than the nixpkgs one: it has to find the
        # system's NetworkManager VPN plugins. env looks it up on PATH.
        network-manager-applet = {
          Unit = {
            Description = "NetworkManager applet";
            PartOf = [ "graphical-session.target" ];
            After = [
              "graphical-session.target"
              "waybar.service" # provides the tray
            ];
            ConditionEnvironment = "WAYLAND_DISPLAY";
          };
          Service.ExecStart = "/usr/bin/env nm-applet --indicator";
          Install.WantedBy = [ "graphical-session.target" ];
        };
      };
}
