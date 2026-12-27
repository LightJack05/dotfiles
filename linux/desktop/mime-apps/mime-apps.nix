{ pkgs, config, ... }:

{
  xdg.configFile."mime-apps.list".source = ./mime-apps.list;

  # Default apps that no other module provides (firefox comes from firefox.nix,
  # thunar from hypr.nix, kitty from kitty.nix).
  home.packages = map config.lib.nixGL.wrap (
    with pkgs;
    [
      imv # images
      mpv # video, audio
      kdePackages.ark # archives
    ]
  );
}
