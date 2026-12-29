{ pkgs, lib, config, ... }:

let
  # Rules of other modules come last.
  base = lib.importJSON ./karabiner.json;
  merged = base // {
    profiles = map (
      profile:
      lib.recursiveUpdate profile {
        complex_modifications.rules =
          profile.complex_modifications.rules ++ config.macos.karabiner.extraRules;
      }
    ) base.profiles;
  };
  configFile = (pkgs.formats.json { }).generate "karabiner.json" merged;
in
{
  options.macos.karabiner.extraRules = lib.mkOption {
    type = lib.types.listOf lib.types.attrs;
    default = [ ];
    description = "Complex modifications to add to macos/karabiner/karabiner.json.";
  };

  # Karabiner-Elements itself (driver + daemons) needs root and is installed by
  # the nix-darwin config (darwin-config repo); this only deploys the config.
  #
  # Copied as a regular, writable file instead of symlinked: Karabiner doesn't
  # notice changes to a symlinked karabiner.json and wants to write into its
  # config directory. Changes made in the Karabiner GUI are overwritten on the
  # next switch - edit macos/karabiner/karabiner.json instead.
  config.home.activation.installKarabinerConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.config/karabiner"
    run install -m 644 ${configFile} "$HOME/.config/karabiner/karabiner.json"
  '';
}
