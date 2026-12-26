{ pkgs, lib, config, ... }:

let
  appDir = "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}";

  # Start a menu-bar app at login (from home-manager's copied app bundle, so
  # macOS permissions stick to a stable path).
  startAtLogin = app: {
    enable = true;
    config = {
      ProgramArguments = [
        "/usr/bin/open"
        "-g"
        "-a"
        "${appDir}/${app}.app"
      ];
      RunAtLoad = true;
    };
  };
in
{
  home.packages = with pkgs; [
    # Launcher, clipboard history, emoji picker, color picker (hypr: wofi,
    # cliphist, wofi-emoji, hyprpicker). Its hotkeys are set inside Raycast.
    raycast
    # Screenshot editor (hypr: grim + slurp + satty); bound to WM+p in AeroSpace.
    shottr
  ];

  launchd.agents = {
    raycast = startAtLogin "Raycast";
    shottr = startAtLogin "Shottr";
  };
}
