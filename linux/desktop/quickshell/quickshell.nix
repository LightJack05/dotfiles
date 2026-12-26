{ pkgs, config, ... }:

{
  # The desktop shell. Not started with the session yet: waybar stays until the
  # shell replaces it. Try it with ./try.sh.
  programs.quickshell = {
    enable = true;
    package = config.lib.nixGL.wrap pkgs.quickshell;
    configs.desktop = ./shell;
    activeConfig = "desktop";
  };
}
