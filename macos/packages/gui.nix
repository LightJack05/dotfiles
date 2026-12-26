{ pkgs, ... }:
{
  # GUI apps and fonts for macOS. Mirrors linux/packages/{gui,desktop}.nix,
  # restricted to what nixpkgs builds for darwin. home-manager copies .app
  # bundles to ~/Applications/Home Manager Apps and fonts to
  # ~/Library/Fonts/HomeManager, so both show up in Spotlight / Font Book.
  #
  # Not available on macOS via nixpkgs (install via the App Store, Homebrew
  # casks or upstream .dmg if needed): gimp, krita, obs-studio, tor-browser,
  # okular, openrgb.
  home.packages = with pkgs; [
    # Apps
    firefox
    google-chrome
    antigravity-ide
    audacity
    blender
    mpv
    obsidian
    libreoffice-bin # libreoffice-fresh is Linux-only

    # CLI bits from linux/packages/desktop.nix
    android-tools
    cowsay

    # Fonts (linux/theme/theme.nix is Linux-only, so kitty's font is pulled in here)
    nerd-fonts.roboto-mono # "RobotoMono Nerd Font" — kitty
    nerd-fonts.symbols-only
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
  ];
}
