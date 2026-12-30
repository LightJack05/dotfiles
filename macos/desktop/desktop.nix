{ pkgs, lib, config, ... }:

# The Hyprland desktop from linux/desktop, as close as macOS gets to it. The two
# are separate on purpose: nothing here uses files from linux/.
{
  imports = [
    ./omniwm/omniwm.nix # window manager and shell
    ./karabiner/karabiner.nix # media keys for the shell
    ./kitty/kitty.nix
    ./defaults/defaults.nix
  ];

  # Screenshot editor (Linux: grim, slurp and Satty), started by init.luau
  home.packages = [ pkgs.shottr ];
  launchd.agents.shottr = {
    enable = true;
    config = {
      # From the copied app bundle, so that its permissions stick to one path.
      ProgramArguments = [
        "/usr/bin/open"
        "-g"
        "-a"
        "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}/Shottr.app"
      ];
      RunAtLoad = true;
    };
  };
}
