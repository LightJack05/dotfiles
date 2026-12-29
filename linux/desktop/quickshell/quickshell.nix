{ pkgs, config, ... }:

let
  # Flight mode, and its key
  wireless-switch = pkgs.runCommandCC "wireless-switch" { } ''
    mkdir -p $out/bin
    $CC -O2 -Wall -Wextra -Werror -o $out/bin/wireless-switch ${./wireless-switch.c}
  '';
in
{
  programs.quickshell = {
    enable = true;
    package = config.lib.nixGL.wrap pkgs.quickshell;
    configs.desktop = ./shell;
    activeConfig = "desktop";
    systemd.enable = true;
  };
  systemd.user.services.quickshell.Unit = {
    PartOf = [ "graphical-session.target" ];
    ConditionEnvironment = "WAYLAND_DISPLAY";
    X-Restart-Triggers = [ "${./shell}" ];
  };

  home.packages = [
    (config.lib.nixGL.wrap pkgs.pavucontrol) # opened from the sound popout
    pkgs.cava # spectrum for the music player
    pkgs.libqalculate # calculator in the launcher
    pkgs.wtype # types the picked emoji
    wireless-switch
    pkgs.bluetui # pairs new devices, opened from the bluetooth popout
  ];
}
