{ pkgs, config, ... }:
let
  gl = config.lib.nixGL.wrap;
in
{
  home.packages = (
    map gl (
      with pkgs;
      [
        google-chrome
        antigravity-ide
        audacity
        blender
        kdePackages.filelight
        gimp
        gnome-calculator
        gnome-keyring
        krita
        obs-studio
        obsidian
        kdePackages.okular
        libreoffice-fresh

        openrgb
        paprefs
        pdfarranger
        seahorse

        system-config-printer
        tor-browser
        wev
      ]
    )
  );
}
