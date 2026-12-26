{ snx, ... }:

{
  xdg.configFile."snx/config.toml".source = ./config.toml;
  xdg.configFile."snx/snippets".source = ./snippets;

  home.packages = [ snx ];
}
