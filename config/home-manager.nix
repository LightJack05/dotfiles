{ pkgs, ... }:

{
  imports = [
  ];

  # Compatibility pin — set once at creation, never bump casually.
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  home.sessionVariables = {
    EDITOR = "nvim";
  };
}
