{ pkgs, ... }:
{
  home.packages = (
    with pkgs;
    [
      jq
      _7zz
      time
      tree
      zip
      unzip
    ]
  );
}
