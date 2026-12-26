{ pkgs, ... }:
{
  home.packages = (
    with pkgs;
    [
      android-tools
      cowsay
      calf
      unicode-emoji
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      brightnessctl # XF86MonBrightness keybinds (hypr)
    ]
  );
}
