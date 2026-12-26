{ ... }:

{
  # User-level macOS preferences (`defaults write`), applied by home-manager on
  # every switch. Some only take effect after logging out and back in.
  targets.darwin.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";

      # Keyboard: key repeat instead of the accent popup (vim!), fast repeat
      # (hyprland: repeat_delay = 200). InitialKeyRepeat/KeyRepeat are in 15ms
      # units: 15 = 225ms delay, 2 = 30ms between repeats.
      ApplePressAndHoldEnabled = false;
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      # F1-F12 are real function keys (workspace bindings); media keys via fn.
      "com.apple.keyboard.fnState" = true;
      # Tab moves focus through all controls in dialogs.
      AppleKeyboardUIMode = 3;

      # No "smart" text substitutions - they break code and shell commands.
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;

      # Natural scrolling for the trackpad; LinearMouse reverses it for mice.
      "com.apple.swipescrolldirection" = true;

      AppleShowAllExtensions = true;
    };

    "com.apple.finder" = {
      AppleShowAllFiles = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      FXPreferredViewStyle = "Nlsv"; # list view
      FXEnableExtensionChangeWarning = false;
      _FXShowPosixPathInTitle = true;
      FXDefaultSearchScope = "SCcf"; # search the current folder
    };

    # No .DS_Store files on network shares and USB drives.
    "com.apple.desktopservices" = {
      DSDontWriteNetworkStores = true;
      DSDontWriteUSBStores = true;
    };
  };
}
