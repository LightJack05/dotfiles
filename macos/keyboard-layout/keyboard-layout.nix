{ lib, ... }:

{
  # macOS port of the xkb us_custom layout (root/usr/share/xkeyboard-config-2/
  # symbols/us_custom): US altgr-intl with ä/ö/ü/ß/€/§ on Option.
  #
  # Copied rather than symlinked: macOS does not reliably pick up symlinked
  # .keylayout files. Select it once under System Settings -> Keyboard ->
  # Input Sources -> "+" -> English -> "US Custom" (log out/in after the first
  # install so it shows up).
  home.activation.installKeyboardLayout = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/Library/Keyboard Layouts"
    run install -m 644 ${./us_custom.keylayout} "$HOME/Library/Keyboard Layouts/us_custom.keylayout"
  '';
}
