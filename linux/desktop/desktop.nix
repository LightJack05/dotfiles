{ ... }:

{
  imports = [
    ./session/session.nix # shared service policy
    ./hypr/hypr.nix
    ./hyprmonitormanager/hyprmonitormanager.nix
    ./quickshell/quickshell.nix # replaces the unused waybar, swaync and wofi
    ./theme/theme.nix
    ./firefox/firefox.nix
    ./mime-apps/mime-apps.nix
  ];
}
