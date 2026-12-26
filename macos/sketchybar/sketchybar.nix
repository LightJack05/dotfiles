{ pkgs, lib, ... }:

# SketchyBar, laid out like waybar/config: workspaces left, the current
# AeroSpace mode (hypr submap) in the center, volume/battery/time/date right.
# Colors follow waybar/style.css.
let
  aerospace = "${pkgs.aerospace}/bin/aerospace";

  # Every workspace AeroSpace knows about (see macos/aerospace/aerospace.nix).
  workspaces = map toString (lib.range 1 40) ++ [ "S" ];

  colors = {
    text = "0xffeaeef9";
    pill = "0x80141414"; # rgba(20,20,20,0.5)
    focused = "0x4d0096ff"; # rgba(0,150,255,0.3)
    mode = "0xffcba6f7"; # mauve
    modeText = "0xff1e1e2e";
    critical = "0xfff38ba8"; # red
  };

  # Show focused + non-empty workspaces, highlight the focused one.
  workspacesPlugin = pkgs.writeShellScript "sketchybar-workspaces" ''
    focused="''${FOCUSED_WORKSPACE:-$(${aerospace} list-workspaces --focused)}"
    nonempty=" $(${aerospace} list-workspaces --monitor all --empty no | tr '\n' ' ') "
    args=()
    for ws in ${lib.concatStringsSep " " workspaces}; do
      if [ "$ws" = "$focused" ]; then
        args+=(--set "ws.$ws" drawing=on background.color=${colors.focused})
      elif [[ "$nonempty" == *" $ws "* ]]; then
        args+=(--set "ws.$ws" drawing=on background.color=${colors.pill})
      else
        args+=(--set "ws.$ws" drawing=off)
      fi
    done
    sketchybar "''${args[@]}"
  '';

  modePlugin = pkgs.writeShellScript "sketchybar-mode" ''
    mode="$(${aerospace} list-modes --current)"
    if [ "$mode" = main ] || [ -z "$mode" ]; then
      sketchybar --set "$NAME" drawing=off
    else
      sketchybar --set "$NAME" drawing=on label="$(echo "$mode" | tr '[:lower:]' '[:upper:]')"
    fi
  '';

  batteryPlugin = pkgs.writeShellScript "sketchybar-battery" ''
    info="$(pmset -g batt)"
    pct="$(echo "$info" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
    [ -z "$pct" ] && { sketchybar --set "$NAME" drawing=off; exit 0; }
    if   [ "$pct" -ge 90 ]; then icon=""
    elif [ "$pct" -ge 60 ]; then icon=""
    elif [ "$pct" -ge 30 ]; then icon=""
    elif [ "$pct" -ge 10 ]; then icon=""
    else icon=""; fi
    echo "$info" | grep -q 'AC Power' && icon=" $icon"
    color=${colors.pill}
    [ "$pct" -le 10 ] && ! echo "$info" | grep -q 'AC Power' && color=${colors.critical}
    sketchybar --set "$NAME" icon="$icon" label="$pct%" background.color="$color"
  '';

  volumePlugin = pkgs.writeShellScript "sketchybar-volume" ''
    vol="''${INFO:-$(osascript -e 'output volume of (get volume settings)')}"
    if   [ "$vol" -ge 60 ]; then icon="󰕾"
    elif [ "$vol" -ge 20 ]; then icon="󰖀"
    elif [ "$vol" -ge 1 ];  then icon="󰕿"
    else icon="󰖁"; fi
    sketchybar --set "$NAME" icon="$icon" label="$vol%"
  '';

  workspaceItems = lib.concatMapStrings (ws: ''
    sketchybar --add item ws.${ws} left \
      --set ws.${ws} label="${ws}" icon.drawing=off drawing=off \
        click_script="${aerospace} workspace ${ws}"
  '') workspaces;
in
{
  programs.sketchybar = {
    enable = true;
    config = ''
      sketchybar --bar position=top height=32 color=0x00000000 \
        padding_left=4 padding_right=4 topmost=window

      sketchybar --default \
        icon.font="RobotoMono Nerd Font:Bold:14.0" \
        label.font="RobotoMono Nerd Font:Bold:12.0" \
        icon.color=${colors.text} label.color=${colors.text} \
        background.color=${colors.pill} background.corner_radius=7 \
        background.height=24 \
        padding_left=2 padding_right=2 \
        icon.padding_left=8 icon.padding_right=4 \
        label.padding_left=8 label.padding_right=8

      # --- left: workspaces ---------------------------------------------------
      ${workspaceItems}
      sketchybar --add event aerospace_workspace_change \
        --add item workspaces_updater left \
        --set workspaces_updater drawing=off script="${workspacesPlugin}" \
        --subscribe workspaces_updater aerospace_workspace_change front_app_switched space_windows_change system_woke

      # --- center: AeroSpace mode (hypr submap) -------------------------------
      sketchybar --add event aerospace_mode_change \
        --add item mode center \
        --set mode drawing=off icon.drawing=off script="${modePlugin}" \
          background.color=${colors.mode} label.color=${colors.modeText} \
        --subscribe mode aerospace_mode_change

      # --- right (added right-to-left): date, time, battery, volume ------------
      sketchybar --add item date right \
        --set date icon.drawing=off update_freq=10 \
          script='sketchybar --set "$NAME" label="$(date +%Y-%m-%d)"' \
        --add item time right \
        --set time icon.drawing=off update_freq=1 \
          script='sketchybar --set "$NAME" label="$(date +%H:%M:%S)"' \
        --add item battery right \
        --set battery update_freq=30 script="${batteryPlugin}" \
        --subscribe battery power_source_change system_woke \
        --add item volume right \
        --set volume script="${volumePlugin}" \
        --subscribe volume volume_change

      sketchybar --update
    '';
  };
}
