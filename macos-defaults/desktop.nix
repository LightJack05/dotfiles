{ ... }:

{
  # Preferences for the AeroSpace + SketchyBar desktop.
  targets.darwin.defaults = {
    NSGlobalDomain = {
      # SketchyBar replaces the menu bar; it still slides in at the top edge.
      _HIHideMenuBar = true;
      # Hold Ctrl+Command and drag anywhere in a window to move it.
      NSWindowShouldDragOnGesture = true;
    };

    "com.apple.dock" = {
      autohide = true;
      show-recents = false;
      # Recommended by AeroSpace: don't reorder Spaces, and group windows by
      # app in Mission Control (otherwise its thumbnails become tiny).
      mru-spaces = false;
      expose-group-apps = true;
    };

    # Recommended by AeroSpace: turn off "Displays have separate Spaces".
    "com.apple.spaces".spans-displays = true;
  };
}
