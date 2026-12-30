{ pkgs, lib, config, ... }:

# Undoes what Home Manager leaves behind on macOS when a profile no longer has it:
# settings (targets.darwin.defaults) and copied files. Like Home Manager does for
# links, it compares the last generation with the new one, so what was never
# managed is never touched. A setting goes back to the default of macOS, not to
# what it was before.
let
  copied = config.macos.copiedFiles;

  # { "com.apple.dock" = { autohide = true; }; }, without what isn't set
  settings =
    defaults: lib.filterAttrs (_: keys: keys != { }) (lib.mapAttrs (_: lib.filterAttrs (_: value: value != null)) defaults);

  managed = pkgs.writeText "macos-managed.json" (
    builtins.toJSON {
      defaults = settings config.targets.darwin.defaults;
      currentHostDefaults = settings config.targets.darwin.currentHostDefaults;
      files = lib.mapAttrs (_: source: "${source}") copied;
    }
  );

  jq = lib.getExe pkgs.jq;
in
{
  options.macos.copiedFiles = lib.mkOption {
    type = lib.types.attrsOf lib.types.path;
    default = { };
    description = "Files to copy into the home directory, for programs that don't work with links.";
  };

  config = {
    # Part of the generation, for the next one to compare with
    home.extraBuilderCommands = "ln -s ${managed} $out/macos-managed.json";

    home.activation.copyFiles = lib.hm.dag.entryAfter [ "writeBoundary" ] (
      lib.concatStrings (
        lib.mapAttrsToList (path: source: ''
          run mkdir -p "$HOME"/${lib.escapeShellArg (dirOf path)}
          run install -m 644 ${source} "$HOME"/${lib.escapeShellArg path}
        '') copied
      )
    );

    # After the agents, as OmniWM changes settings itself until it is stopped.
    home.activation.cleanUpMacos =
      lib.hm.dag.entryAfter [ "copyFiles" "setDarwinDefaults" "setupLaunchAgents" ]
        ''
          oldManaged="''${oldGenPath:-}/macos-managed.json"
          if [[ -f "$oldManaged" ]]; then
            # Settings that are gone: the option, the domain and the key
            while IFS=$'\t' read -r option domain key; do
              verboseEcho "Resetting $domain $key"
              flags=()
              [[ $option != currentHostDefaults ]] || flags=(-currentHost)
              # Fails if somebody has already deleted it.
              run /usr/bin/defaults "''${flags[@]}" delete "$domain" "$key" 2>/dev/null || true
            done < <(${jq} -rn --slurpfile old "$oldManaged" --slurpfile new ${managed} '
              ("defaults", "currentHostDefaults") as $option
              | $old[0][$option] | to_entries[] | .key as $domain | .value | keys[] as $key
              | select($new[0][$option][$domain] // {} | has($key) | not)
              | [$option, $domain, $key] | @tsv')

            # Copied files that are gone. One that was changed since is kept next to it.
            while IFS=$'\t' read -r path source; do
              file="$HOME/$path"
              [[ -f "$file" ]] || continue
              if cmp -s "$file" "$source"; then
                run rm "$file"
              else
                warnEcho "$file was changed and is now $file.old"
                run mv "$file" "$file.old"
              fi
            done < <(${jq} -rn --slurpfile old "$oldManaged" --slurpfile new ${managed} \
              '$old[0].files | to_entries[] | select(.key as $path | $new[0].files | has($path) | not) | [.key, .value] | @tsv')

            # The Dock only reads its settings when it starts.
            dock='.defaults["com.apple.dock"]'
            if [[ "$(${jq} -S "$dock" "$oldManaged")" != "$(${jq} -S "$dock" ${managed})" ]]; then
              run /usr/bin/killall Dock || true
            fi
          fi
          unset oldManaged
        '';
  };
}
