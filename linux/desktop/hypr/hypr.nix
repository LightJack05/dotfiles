{ pkgs, lib, config, ... }:

let
  gl = config.lib.nixGL.wrap;
in
{
  # Hyprland itself is installed by the OS. Files are linked one by one because
  # hyprmonitormanager writes display.lua into the same directory.
  xdg.configFile = {
    "hypr/hyprland.lua".source = ./hyprland.lua;
    "hypr/keymaps.lua".source = ./keymaps.lua;
    "hypr/workspace-rules.lua".source = ./workspace-rules.lua;
    "hypr/keymaps".source = ./keymaps;
    "hypr/hypridle.conf".source = ./hypridle.conf;
    "hypr/hyprlock.conf".source = ./hyprlock.conf;
    "hypr/hyprpaper.conf".source = ./hyprpaper.conf;
    "hypr/.luarc.json".source = ./.luarc.json;
  };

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
    allowImages = true;
  };
  systemd.user.services = {
    hypridle.Unit.X-Restart-Triggers = [ "${./hypridle.conf}" ];
    hyprpaper.Unit = {
      X-Restart-Triggers = [ "${./hyprpaper.conf}" ];
      # Wallpapers are not part of this repo; skip hyprpaper without them.
      ConditionPathIsDirectory = "%h/Wallpapers";
    };
    cliphist-images.Unit.ConditionEnvironment = "WAYLAND_DISPLAY";
    cliphist = {
      Unit.ConditionEnvironment = "WAYLAND_DISPLAY";
      # The module watches every type; cliphist-images records the images.
      Service.ExecStart = lib.mkForce "${lib.getExe' pkgs.wl-clipboard "wl-paste"} --type text --watch ${lib.getExe pkgs.cliphist} store";
    };
  };

  home.packages =
    (map gl (with pkgs; [
      hyprpicker # SUPER+x color picker
      # Screenshot pipeline (Print: grim | slurp | satty)
      grim
      slurp
      satty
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
