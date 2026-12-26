{ pkgs, lib, config, ... }:

let
  gl = config.lib.nixGL.wrap;
in
{
  # Hyprland itself is managed by the OS (Arch) since it must be registered for
  # all users; home-manager only deploys the config. These are Hyprland 0.56+
  # native Lua configs (the `hl` API) plus the plain hypridle/hyprlock/hyprpaper
  # confs.
  #
  # Files are symlinked individually (not the whole ~/.config/hypr dir) on
  # purpose: display.lua is generated at runtime by hyprmonitormanager and must
  # stay a real, writable file, so the directory itself is left unmanaged.
  xdg.configFile = {
    "hypr/hyprland.lua".source = ./hyprland.lua;
    "hypr/keymaps.lua".source = ./keymaps.lua;
    "hypr/workspace-rules.lua".source = ./workspace-rules.lua;
    "hypr/keymaps".source = ./keymaps; # whole submap tree
    "hypr/hypridle.conf".source = ./hypridle.conf;
    "hypr/hyprlock.conf".source = ./hyprlock.conf;
    "hypr/hyprpaper.conf".source = ./hyprpaper.conf;
    "hypr/.luarc.json".source = ./.luarc.json; # editor/LSP stubs pointer only
  };

  # Session services (restart policy: linux/desktop/session/session.nix). hypridle and
  # hyprpaper read the plain config files deployed above.
  services.hypridle.enable = true;
  services.hyprpaper = {
    enable = true;
    package = gl pkgs.hyprpaper;
  };
  services.easyeffects = {
    enable = true;
    package = gl pkgs.easyeffects;
  };
  services.cliphist = {
    enable = true;
    allowImages = false;
  };
  systemd.user.services = {
    hypridle.Unit.X-Restart-Triggers = [ "${./hypridle.conf}" ];
    hyprpaper.Unit = {
      X-Restart-Triggers = [ "${./hyprpaper.conf}" ];
      # Wallpapers are not part of this repo; skip hyprpaper without them.
      ConditionPathIsDirectory = "%h/Wallpapers";
    };
    cliphist = {
      Unit.ConditionEnvironment = "WAYLAND_DISPLAY";
      # The module watches every type; record text only.
      Service.ExecStart = lib.mkForce "${lib.getExe' pkgs.wl-clipboard "wl-paste"} --type text --watch ${lib.getExe pkgs.cliphist} store";
    };
  };

  # Tools invoked from the Hyprland config above (keybinds).
  home.packages =
    (map gl (with pkgs; [
      # Hyprland ecosystem
      hyprpicker # SUPER+x color picker
      # Screenshot pipeline (Print: grim | slurp | satty)
      grim
      slurp
      satty
      # Media keys
      playerctl
      # File manager (SUPER+E) + its thumbnailer
      thunar
      tumbler
      firefox # SUPER+B + workspace autostart
    ]))
    ++ (with pkgs; [
      wl-clipboard # wl-copy / wl-paste (clipboard + color picker)
      brightnessctl # XF86MonBrightness keys
      calf # effect plugins for easyeffects
    ]);
}
