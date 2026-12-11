{ pkgs, ... }:

{
  imports = [
    ../kitty/kitty.nix
    ../swaync/swaync.nix
    ../waybar/waybar.nix
    ../wofi/wofi.nix
    ../hypr/hypr.nix
    ../hyprmonitormanager/hyprmonitormanager.nix
    ../theme/theme.nix
    ../mime-apps/mime-apps.nix
    ./headless.nix
    ../packages/gui.nix
    ../packages/desktop.nix
  ];
}
