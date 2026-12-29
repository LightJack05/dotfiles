{ ... }:

let
  trackpad = {
    TrackpadThreeFingerHorizSwipeGesture = 0;
    TrackpadFourFingerHorizSwipeGesture = 2;
  };
in
{
  # Preferences for the OmniWM desktop, on top of macos/defaults/base.nix.
  targets.darwin.defaults = {
    NSGlobalDomain = {
      # The shell replaces the menu bar.
      _HIHideMenuBar = true;
      # Hold Ctrl+Command and drag anywhere in a window to move it.
      NSWindowShouldDragOnGesture = true;
    };

    "com.apple.dock" = {
      autohide = true;
      show-recents = false;
      # Keep the order of Spaces.
      mru-spaces = false;
    };

    # "Displays have separate Spaces" on: OmniWM does nothing without it. Takes
    # effect after logging out.
    "com.apple.spaces".spans-displays = false;

    # Swiping with three fingers belongs to OmniWM, with four to macOS.
    "com.apple.AppleMultitouchTrackpad" = trackpad;
    "com.apple.driver.AppleBluetoothMultitouch.trackpad" = trackpad;

    # No window tiling by macOS itself
    "com.apple.WindowManager" = {
      EnableTilingByEdgeDrag = false;
      EnableTopTilingByEdgeDrag = false;
      EnableTilingOptionAccelerator = false;
      EnableTiledWindowMargins = false;
      # A click on the wallpaper doesn't push the windows aside.
      EnableStandardClickToShowDesktop = false;
    };
  };
}
