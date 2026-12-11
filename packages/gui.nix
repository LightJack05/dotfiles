{ pkgs, config, ... }:
let
  gl = config.lib.nixGL.wrap;
in
{
  home.packages = (
    map gl (
      with pkgs;
      [
        firefox
        google-chrome
        antigravity-ide
        audacity
        blender
        kdePackages.ark
        easyeffects
        kdePackages.filelight
        gimp
        gnome-calculator
        gnome-keyring
        krita
        imv
        mpv
        obs-studio
        obsidian
        kdePackages.okular
        libreoffice-fresh

        blueman # blueman-manager — waybar bluetooth on-click
        openrgb
        paprefs
        pavucontrol
        pdfarranger
        seahorse

        system-config-printer
        tor-browser
        wev
      ]
    )
  );
}
