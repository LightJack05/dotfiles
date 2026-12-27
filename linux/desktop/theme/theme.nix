{ pkgs, lib, ... }:

# One palette for every toolkit. Each takes its colors from somewhere else:
#
#   GTK 3, libhandy  the theme adw-gtk3, which looks like GTK 4, and gtk-3.0/gtk.css
#   GTK 4            the same theme and gtk-4.0/gtk.css
#   libadwaita       ignores themes, but reads gtk-4.0/gtk.css
#   Qt and KDE       kdeglobals, through the KDE platform theme and Breeze
#   portals, web     dark mode and accent color from dconf
#
# On Wayland, GTK takes the theme's name from dconf rather than settings.ini.
# Home Manager writes both.
let
  colors = import ./palette.nix;

  iconTheme = {
    name = "Fluent-dark";
    package = pkgs.fluent-icon-theme;
  };
  font = {
    name = "Adwaita Sans";
    mono = "Adwaita Mono";
    size = 11;
  };

  # The color names of libadwaita, which adw-gtk3 shares.
  gtkColors = {
    accent_color = colors.accent;
    accent_bg_color = colors.accent;
    accent_fg_color = colors.onColor;
    destructive_color = colors.red;
    destructive_bg_color = colors.red;
    destructive_fg_color = colors.onColor;
    success_color = colors.green;
    success_bg_color = colors.green;
    success_fg_color = colors.onColor;
    warning_color = colors.yellow;
    warning_bg_color = colors.yellow;
    warning_fg_color = colors.onColor;
    error_color = colors.red;
    error_bg_color = colors.red;
    error_fg_color = colors.onColor;

    window_bg_color = colors.window;
    window_fg_color = colors.text;
    view_bg_color = colors.view;
    view_fg_color = colors.text;
    headerbar_bg_color = colors.window;
    headerbar_fg_color = colors.text;
    headerbar_backdrop_color = colors.window;
    sidebar_bg_color = colors.window;
    sidebar_fg_color = colors.text;
    sidebar_backdrop_color = colors.window;
    secondary_sidebar_bg_color = colors.window;
    secondary_sidebar_fg_color = colors.text;
    secondary_sidebar_backdrop_color = colors.window;
    card_bg_color = colors.raised;
    card_fg_color = colors.text;
    dialog_bg_color = colors.raised;
    dialog_fg_color = colors.text;
    popover_bg_color = colors.raised;
    popover_fg_color = colors.text;
    thumbnail_bg_color = colors.raised;
    thumbnail_fg_color = colors.text;
    overview_bg_color = colors.view;
    overview_fg_color = colors.text;
  };
  gtkCss = lib.concatStrings (
    lib.mapAttrsToList (name: color: "@define-color ${name} ${color};\n") gtkColors
  );

  # KDE color scheme. Every set has the same text and highlight colors.
  kdeSet =
    background: alternate:
    {
      BackgroundNormal = background;
      BackgroundAlternate = alternate;
      DecorationFocus = colors.accent;
      DecorationHover = colors.accent;
      ForegroundNormal = colors.text;
      ForegroundInactive = colors.textDim;
      ForegroundActive = colors.accent;
      ForegroundLink = colors.accent;
      ForegroundVisited = colors.purple;
      ForegroundNegative = colors.red;
      ForegroundNeutral = colors.orange;
      ForegroundPositive = colors.green;
    };
  kdeColors = {
    "Colors:View" = kdeSet colors.view colors.window;
    "Colors:Window" = kdeSet colors.window colors.raised;
    "Colors:Button" = kdeSet colors.raised colors.hover;
    "Colors:Header" = kdeSet colors.window colors.window;
    "Colors:Header][Inactive" = kdeSet colors.window colors.window;
    "Colors:Tooltip" = kdeSet colors.raised colors.window;
    "Colors:Complementary" = kdeSet colors.view colors.window;
    "Colors:Selection" = kdeSet colors.accent colors.accent // {
      ForegroundNormal = colors.onColor;
      ForegroundInactive = colors.onColor;
      ForegroundActive = colors.onColor;
      ForegroundLink = colors.onColor;
      ForegroundVisited = colors.onColor;
    };
    # Breeze's own values: disabled things fade, inactive windows don't change.
    "ColorEffects:Disabled" = {
      Color = "56,56,56";
      ColorAmount = 0;
      ColorEffect = 0;
      ContrastAmount = 0.65;
      ContrastEffect = 1;
      IntensityAmount = 0.1;
      IntensityEffect = 2;
    };
    "ColorEffects:Inactive".Enable = false;
    WM = {
      activeBackground = colors.window;
      activeForeground = colors.text;
      inactiveBackground = colors.window;
      inactiveForeground = colors.textDim;
    };
  };
  schemeName = "DesktopShell";
  toKde = lib.generators.toINI { };

  kdeFont = family: "${family},${toString font.size},-1,5,50,0,0,0,0,0";
in
{
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    inherit iconTheme;
    font = { inherit (font) name size; };

    gtk3 = {
      extraConfig = {
        gtk-application-prefer-dark-theme = 1;
        gtk-decoration-layout = "icon:";
      };
      extraCss = gtkCss;
    };
    gtk4 = {
      # Without the package, or Home Manager would load the theme into libadwaita
      # apps as well, which bring their own.
      theme.name = "adw-gtk3-dark";
      extraConfig = {
        gtk-application-prefer-dark-theme = 1;
        gtk-decoration-layout = "icon:";
      };
      extraCss = gtkCss;
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      accent-color = "blue";
    };
    "org/gnome/desktop/wm/preferences".button-layout = "icon:";
  };

  qt = {
    enable = true;
    platformTheme.name = "kde";
    style.name = "breeze";
  };
  xdg.configFile."kdeglobals".text = toKde (
    kdeColors
    // {
      General = {
        ColorScheme = schemeName;
        font = kdeFont font.name;
        menuFont = kdeFont font.name;
        toolBarFont = kdeFont font.name;
        fixed = kdeFont font.mono;
      };
      Icons.Theme = iconTheme.name;
      KDE.widgetStyle = "breeze";
    }
  );
  # For apps with a color scheme menu of their own.
  xdg.dataFile."color-schemes/${schemeName}.colors".text = toKde (
    kdeColors
    // {
      General = {
        ColorScheme = schemeName;
        Name = "Desktop Shell";
      };
    }
  );

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    name = "DesktopShell";
    package = pkgs.callPackage ./cursor.nix { };
    size = 24;
  };

  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    adwaita-fonts # Adwaita Sans / Mono — GTK + Qt UI font
    roboto # "Roboto" family — hyprlock labels
    nerd-fonts.roboto-mono # "RobotoMono Nerd Font" — hyprlock (kitty.nix lists it too)
    noto-fonts # broad script + emoji coverage
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    nerd-fonts.symbols-only # "Symbols Nerd Font" — icon glyphs (quickshell etc.)
  ];
}
