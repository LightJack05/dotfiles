{
  pkgs,
  lib,
  config,
  ...
}:

let
  colors = import ../theme/palette.nix;

  # The palette as CSS variables, for both style sheets.
  variables = ''
    :root {
      --shell-view: ${colors.view};
      --shell-window: ${colors.window};
      --shell-raised: ${colors.raised};
      --shell-border: ${colors.border};
      --shell-text: ${colors.text};
      --shell-text-dim: ${colors.textDim};
      --shell-on-color: ${colors.onColor};
      --shell-accent: ${colors.accent};
      /* As in the bar */
      --shell-frame: color-mix(in srgb, ${colors.view} 68%, transparent);
      --shell-raised-clear: rgba(255, 255, 255, 0.08);
      --shell-hover-clear: rgba(255, 255, 255, 0.13);
      --shell-outline: rgba(255, 255, 255, 0.12);
    }
  '';
  chrome = pkgs.runCommandLocal "firefox-chrome" { inherit variables; } ''
    mkdir "$out"
    for sheet in userChrome userContent; do
      { cat ${./.}/$sheet.css; printf '%s' "$variables"; } > "$out/$sheet.css"
    done
  '';
in
{
  home.packages = [
    (config.lib.nixGL.wrap (
      pkgs.firefox.override {
        extraPrefs = ''
          // Load userChrome.css and userContent.css.
          defaultPref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
        '';
      }
    ))
  ];

  # Profiles have random names and differ between machines, so link the style
  # sheets into all of them. A new profile gets them with the next switch.
  home.activation.firefoxChrome = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for root in "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox"; do
      [[ -f "$root/profiles.ini" ]] || continue
      while IFS= read -r path; do
        [[ "$path" == /* ]] || path="$root/$path"
        [[ -d "$path" ]] || continue
        run mkdir -p "$path/chrome"
        for sheet in userChrome.css userContent.css; do
          target="$path/chrome/$sheet"
          # Replace only our own links, never a style sheet of the user.
          if [[ ! -e "$target" && ! -L "$target" ]] ||
            [[ -L "$target" && "$(readlink "$target")" == ${builtins.storeDir}/*-firefox-chrome/* ]]; then
            run ln -sfn "${chrome}/$sheet" "$target"
          else
            warnEcho "Keeping $target, which is not from the dotfiles"
          fi
        done
      done < <(${lib.getExe pkgs.gnused} -n 's/^Path=//p' "$root/profiles.ini")
    done
  '';
}
