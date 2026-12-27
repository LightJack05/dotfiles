{ ... }:

{
  imports = [
    ./session/session.nix # shared service policy, nm-applet
    ./hypr/hypr.nix
    ./hyprmonitormanager/hyprmonitormanager.nix
    ./quickshell/quickshell.nix
    ./swaync/swaync.nix
    ./theme/theme.nix
    ./mime-apps/mime-apps.nix
  ];
}
