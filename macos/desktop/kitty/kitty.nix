{ ... }:

{
  # What Hyprland does for kitty on Linux: blur what is behind it, and no title
  # bar. Read by apps/kitty/kitty.conf.
  xdg.configFile."kitty/kitty.d/desktop.conf".text = ''
    background_blur 40
    # Keeps the rounded corners.
    hide_window_decorations titlebar-only
  '';
}
