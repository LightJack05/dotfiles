{ pkgs, lib, config, ... }:

# OmniWM is both the window manager (Linux: Hyprland) and the shell (Linux:
# Quickshell). See README.md in this directory.
let
  # Shows a random picture from ~/Wallpapers on all screens.
  wallpaper = pkgs.writeShellScript "next-wallpaper" ''
    set -u
    picture=$(/usr/bin/find -L "$HOME/Wallpapers" -type f \
      \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.heic' -o -iname '*.webp' \) \
      2>/dev/null | /usr/bin/sort -R | /usr/bin/head -n 1)
    [ -n "$picture" ] || exit 0
    exec /usr/bin/osascript - "$picture" <<'EOF'
    on run arguments
      tell application "System Events" to tell every desktop to set picture to item 1 of arguments
    end run
    EOF
  '';

  # What the scripts need to know about this system
  apps = pkgs.writeText "omniwm-apps.luau" ''
    --!strict
    return {
        firefox = "${pkgs.firefox}/Applications/Firefox.app/Contents/MacOS/firefox",
        kitty = "${pkgs.kitty}/bin/kitty",
        tmux = "${pkgs.tmux}/bin/tmux",
        btop = "${pkgs.btop}/bin/btop",
        wallpaper = "${wallpaper}",
        agent = "${config.launchd.agents.omniwm.config.Label}",
        -- Older versions reject settings.luau because of the setting.
        modifierDrag = ${lib.boolToString (lib.versionAtLeast config.programs.omniwm.package.version "0.9.6")},
    }
  '';

  # The style with the fonts of the Linux shell, icons included
  shell = pkgs.runCommandLocal "omniwm-shell-desktop" { } ''
    cp -r ${./shell/desktop} "$out"
    chmod -R u+w "$out"
    mkdir "$out/fonts"
    cp ${pkgs.adwaita-fonts}/share/fonts/Adwaita/AdwaitaSans-Regular.ttf \
      ${pkgs.nerd-fonts.symbols-only}/share/fonts/truetype/NerdFonts/Symbols/SymbolsNerdFont-Regular.ttf \
      "$out/fonts/"
  '';
in
{
  # Home Manager's module still writes the settings as TOML, which OmniWM 0.9 no
  # longer reads. So leave its settings unset and link the Luau files.
  programs.omniwm.enable = true;

  assertions = [
    {
      assertion = lib.versionAtLeast config.programs.omniwm.package.version "0.9.5";
      message = "macos/desktop/omniwm is written for OmniWM 0.9.5 and newer.";
    }
  ];

  xdg.configFile = {
    "omniwm/settings.luau".source = ./settings.luau;
    "omniwm/init.luau".source = ./init.luau;
    "omniwm/apps.luau".source = apps;
    # OmniWM puts its own files next to these two.
    "omniwm/shell/shell.luau".text = ''
      return { profile = "desktop" }
    '';
    "omniwm/shell/desktop".source = shell;
  };
}
