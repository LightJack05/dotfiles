{ pkgs, ... }:

{
  imports = [
    ../apps/kitty/kitty.nix
    ../linux/swaync/swaync.nix
    ../linux/waybar/waybar.nix
    ../linux/wofi/wofi.nix
    ../linux/session/session.nix
    ../linux/hypr/hypr.nix
    ../linux/hyprmonitormanager/hyprmonitormanager.nix
    ../linux/theme/theme.nix
    ../linux/mime-apps/mime-apps.nix
    ./headless.nix
    ../linux/packages/gui.nix
    ../linux/packages/desktop.nix
  ];
}
