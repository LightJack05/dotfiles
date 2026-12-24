{ pkgs, ... }:

{
  # macOS with the stock window manager: everything from `headless`, plus the
  # parts of `desktop` that work on macOS, a Linux-style keyboard (Karabiner +
  # the us_custom layout), LinearMouse and sane macOS defaults. The Wayland
  # desktop (Hyprland, waybar, wofi, swaync, hyprmonitormanager), GTK/Qt
  # theming and xdg mime-apps are Linux-only and therefore left out.
  imports = [
    ./headless.nix
    ../kitty/kitty.nix
    ../karabiner/karabiner.nix
    ../keyboard-layout/keyboard-layout.nix
    ../linearmouse/linearmouse.nix
    ../macos-defaults/base.nix
    ../packages/macos.nix
  ];
}
