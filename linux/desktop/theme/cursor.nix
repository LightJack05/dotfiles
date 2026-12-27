{
  lib,
  runCommandLocal,
  bibata-cursors,
  clickgen,
  resvg,
}:

# The rounded cursors of Bibata in the colors of the desktop shell, rendered from
# their SVG sources.
let
  colors = import ./palette.nix;
  name = "DesktopShell";

  # Color in the sources = color in the theme.
  replacements = {
    "#00FF00" = colors.view; # body
    "#0000FF" = colors.text; # outline
    "#FF0000" = colors.view; # behind the spinner

    # The spinner
    "#32A0DA" = colors.accent;
    "#7EBA41" = colors.green;
    "#FCB813" = colors.yellow;
    "#F05024" = colors.red;

    # Resizing at a corner, one color for each in the sources
    "#4FADDF" = colors.accent;
    "#96C865" = colors.accent;
    "#FDBE2A" = colors.accent;
    "#F1613A" = colors.accent;

    # Badges
    "#FE0000" = colors.red; # not allowed
    "#06B231" = colors.green; # copy
    "#606060" = colors.purple; # link
    "#F27400" = colors.orange; # ask
    "#5F3BE4" = colors.purple; # context menu
    "#179DD8" = colors.accent; # move
    "#0A6857" = colors.accent; # pin
    "#2C2C2C" = colors.raised; # person
  };
  recolor = lib.concatStringsSep ";" (lib.mapAttrsToList (from: to: "s/${from}/${to}/g") replacements);
in
runCommandLocal "desktop-shell-cursors"
  {
    nativeBuildInputs = [
      clickgen
      resvg
    ];
    meta.license = lib.licenses.gpl3Only;
  }
  ''
    cp -r --no-preserve=mode ${bibata-cursors.src} source
    cd source
    mkdir bitmaps
    find -L svg/modern -name '*.svg' | while read -r svg; do
      png="bitmaps/$(basename "$svg" .svg).png"
      sed "${recolor}" "$svg" > recolored.svg
      resvg --width 256 --height 256 recolored.svg "$png"
    done

    ctgen configs/normal/x.build.toml -p x11 -d "$PWD/bitmaps" -n '${name}' \
      -c 'Bibata in the colors of the desktop shell'
    mkdir -p "$out/share/icons"
    cp -r themes/${name} "$out/share/icons/"
  ''
