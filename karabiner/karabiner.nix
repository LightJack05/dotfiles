{ config, ... }:

{
  # Karabiner-Elements itself (driver + daemons) is installed system-wide by
  # nix-darwin (darwin/configuration.nix, services.karabiner-elements); this
  # only deploys the config.
  #
  # Karabiner wants to write into its config directory (keyboard type
  # selection, automatic backups) and does not notice changes to a symlinked
  # karabiner.json, so the whole directory is linked - out of store, straight
  # to this repo. Changes made in the Karabiner GUI therefore show up as a git
  # diff. Assumes the repo lives at ~/dotfiles.
  xdg.configFile."karabiner".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/karabiner/config";
}
