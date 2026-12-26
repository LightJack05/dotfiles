{ pkgs, ... }:

let
  gtkTheme = {
    name = "Breeze-Dark";
    package = pkgs.kdePackages.breeze-gtk;
  };
  iconTheme = {
    name = "Fluent-dark";
    package = pkgs.fluent-icon-theme;
  };
  qtStyle = "breeze"; # Qt widget style (QT_STYLE_OVERRIDE)
  colorScheme = "${pkgs.kdePackages.breeze}/share/color-schemes/BreezeDark.colors";
  font = {
    name = "Adwaita Sans";
    mono = "Adwaita Mono";
    size = 11;
  };

  # Outside Plasma, KDE apps read their palette from kdeglobals, so build it from
  # the upstream color scheme and add the widget style, fonts and icons.
  fontSpec = family: "${family},${toString font.size},-1,5,50,0,0,0,0,0";
  kdeglobals = pkgs.runCommandLocal "kdeglobals" { } ''
    cp ${colorScheme} "$out"
    chmod +w "$out"
    sed=${pkgs.gnused}/bin/sed
    # widget style — [KDE] group already exists in the color scheme file
    "$sed" -i '/^\[KDE\]/a widgetStyle=${qtStyle}' "$out"
    # fonts — [General] group already exists in the color scheme file
    "$sed" -i '/^\[General\]/a font=${fontSpec font.name}\nfixed=${fontSpec font.mono}\nmenuFont=${fontSpec font.name}\ntoolBarFont=${fontSpec font.name}' "$out"
    # icon theme — new group
    printf '\n[Icons]\nTheme=${iconTheme.name}\n' >> "$out"
  '';
in
{
  gtk = {
    enable = true;
    theme = gtkTheme;
    iconTheme = iconTheme;
    font = {
      inherit (font) name size;
    };

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
      gtk-decoration-layout = "icon:";
      gtk-cursor-theme-name = "default";
      gtk-cursor-theme-size = 24;
      gtk-xft-antialias = 1;
      gtk-xft-hinting = 1;
      gtk-xft-hintstyle = "hintslight";
      gtk-xft-rgba = "rgb";
      gtk-sound-theme-name = "ocean";
    };
    gtk4 = {
     theme.name = "Adwaita-dark";
     extraConfig = {
      gtk-application-prefer-dark-theme = 1;
      gtk-cursor-theme-name = "default";
      gtk-cursor-theme-size = 24;
     };
    };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    accent-color = "purple";
  };

  qt = {
    enable = true;
    platformTheme.name = "kde";
    style.name = qtStyle;
  };

  xdg.configFile."kdeglobals".source = kdeglobals;

  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    adwaita-fonts # Adwaita Sans / Mono — GTK + Qt UI font
    roboto # "Roboto" family — hyprlock labels
    nerd-fonts.roboto-mono # "RobotoMono Nerd Font" — hyprlock (kitty.nix lists it too)
    noto-fonts # broad script + emoji coverage
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    nerd-fonts.symbols-only # "Symbols Nerd Font" — icon-glyph fallback (waybar etc.)
  ];
}
