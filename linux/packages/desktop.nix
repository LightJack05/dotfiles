{ pkgs, ... }:
{
  home.packages = (
    with pkgs;
    [
      android-tools
      cowsay
      unicode-emoji
    ]
  );
}
