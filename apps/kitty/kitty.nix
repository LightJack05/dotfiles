{ pkgs, config, ... }:

{
  xdg.configFile."kitty/kitty.conf".source = ./kitty.conf;

  home.packages = [
    (config.lib.nixGL.wrap pkgs.kitty)
    pkgs.nerd-fonts.roboto-mono # font_family in kitty.conf
    pkgs.nerd-fonts.symbols-only # icon-glyph fallback
  ];
}
