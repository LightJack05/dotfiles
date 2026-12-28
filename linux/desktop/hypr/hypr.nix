{ pkgs, lib, config, ... }:

let
  gl = config.lib.nixGL.wrap;

  colors = import ../theme/palette.nix;
  hex = lib.removePrefix "#";
  rgb = color: "rgb(${hex color})";
  # The palette for hyprlock. The frame is as translucent as the bar.
  hyprlockColors = ''
    $view = ${rgb colors.view}
    $frame = rgba(${hex colors.view}ae)
    $outline = rgba(ffffff1e)
    $raised = rgba(ffffff14)
    $text = ${rgb colors.text}
    $textDim = ${rgb colors.textDim}
    $textDimHex = ${hex colors.textDim}
    $accent = ${rgb colors.accent}
    $yellow = ${rgb colors.yellow}
    $red = ${rgb colors.red}
  '';

  # Locks with the current wallpaper in the background. Nothing in here may keep
  # hyprlock from starting.
  lockScreen = pkgs.writeShellScriptBin "lock-screen" ''
    # Ask whether the session is locked, not whether hyprlock runs: after
    # unlocking it lingers until PAM stops waiting for a fingerprint.
    if [ "$(timeout 1 hyprctl locked 2>/dev/null)" = true ] && pidof hyprlock >/dev/null; then
      exit
    fi
    # "eDP-1: /path/to/wallpaper", one line for each monitor
    LOCK_WALLPAPER="$(timeout 1 hyprctl hyprpaper listactive 2>/dev/null | sed -n '1s/^[^:]*: //p')"
    [ -r "$LOCK_WALLPAPER" ] || LOCK_WALLPAPER=
    export LOCK_WALLPAPER
    exec hyprlock
  '';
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
    "hypr/hyprlock.conf".text = hyprlockColors + builtins.readFile ./hyprlock.conf;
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
      # btop workspace
      btop
      hyprpicker # SUPER+x color picker
      # Screenshot pipeline (Print: grim | slurp | satty)
      grim
      slurp
      satty
      playerctl
      # File manager (SUPER+E) + its thumbnailer
      thunar
      tumbler
    ]))
    ++ [ lockScreen ]
    ++ (with pkgs; [
      wl-clipboard # wl-copy / wl-paste (clipboard + color picker)
      brightnessctl # XF86MonBrightness keys
      calf # effect plugins for easyeffects
    ]);
}
