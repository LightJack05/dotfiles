{ ... }:

{
  # The Hyprland desktop session. Profiles import only this file.
  imports = [
    ./session/session.nix # shared service policy, nm-applet
    ./hypr/hypr.nix
    ./hyprmonitormanager/hyprmonitormanager.nix
    ./waybar/waybar.nix
    ./swaync/swaync.nix
    ./wofi/wofi.nix
    ./theme/theme.nix
    ./mime-apps/mime-apps.nix
  ];
}
