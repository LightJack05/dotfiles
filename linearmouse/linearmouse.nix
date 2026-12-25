{ config, ... }:

{
  # LinearMouse: separate mouse and trackpad settings, which macOS can't do.
  # The trackpad uses macOS natural scrolling (set in macos-defaults), and the
  # mouse gets it reversed back plus a flat acceleration curve
  # (hyprland: accel_profile = flat, natural_scroll only on the touchpad).
  home.file."Library/Application Support/linearmouse/linearmouse.json".source = ./linearmouse.json;

  launchd.agents.linearmouse = {
    enable = true;
    config = {
      ProgramArguments = [
        "/usr/bin/open"
        "-g"
        "-a"
        "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}/LinearMouse.app"
      ];
      RunAtLoad = true;
    };
  };
}
