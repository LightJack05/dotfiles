{ lib, ... }:

{
  # Karabiner-Elements itself (driver + daemons) needs root and is installed by
  # the nix-darwin config (darwin-config repo); this only deploys the config.
  #
  # Copied as a regular, writable file instead of symlinked: Karabiner doesn't
  # notice changes to a symlinked karabiner.json and wants to write into its
  # config directory. Changes made in the Karabiner GUI are overwritten on the
  # next switch - edit macos/karabiner/karabiner.json instead.
  home.activation.installKarabinerConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.config/karabiner"
    run install -m 644 ${./karabiner.json} "$HOME/.config/karabiner/karabiner.json"
  '';
}
