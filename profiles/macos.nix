{ pkgs, ... }:

{
  # macOS (nix-darwin-less, standalone home-manager) profile: everything from
  # `headless` plus the parts of `desktop` that work on macOS. The Wayland
  # desktop (Hyprland, waybar, wofi, swaync, hyprmonitormanager), GTK/Qt
  # theming and xdg mime-apps are Linux-only and therefore left out.
  imports = [
    ./headless.nix
    ../kitty/kitty.nix
    ../packages/macos.nix
  ];
}
