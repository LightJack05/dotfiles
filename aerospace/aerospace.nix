{ pkgs, lib, ... }:

# AeroSpace port of the Hyprland setup (hypr/keymaps*, hypr/workspace-rules.lua).
#
# The window-manager modifier ("WM" below) is Ctrl+Option+Command. Karabiner
# (karabiner/config/karabiner.json) sends it from the Option key and from Caps
# Lock, so it plays the role of SUPER. Because WM already contains Ctrl and
# Option, the Hyprland SUPER+CTRL / SUPER+ALT combos can't exist on top of it:
#   - focus left/right/up/down moved from SUPER+CTRL+hjkl to WM+SHIFT+hjkl
#   - workspaces 21-40 (SUPER+ALT+n) are reachable through the WORKSPACE and
#     MOVE modes (WM+w / WM+m, then alt+n), exactly like the Hyprland submaps.
let
  wm = "ctrl-alt-cmd";

  aerospace = "${pkgs.aerospace}/bin/aerospace";
  sketchybar = "${pkgs.sketchybar}/bin/sketchybar";
  firefox = "${pkgs.firefox}/Applications/Firefox.app/Contents/MacOS/firefox";
  kitty = "${pkgs.kitty}/bin/kitty --single-instance";
  tmux = "${pkgs.tmux}/bin/tmux";

  # Tell SketchyBar that the binding mode changed (shown in the bar's center).
  modeTrigger = "exec-and-forget ${sketchybar} --trigger aerospace_mode_change";
  enterMode = mode: [
    "mode ${mode}"
    modeTrigger
  ];

  # Hyprland's on_created_empty: when one of these workspaces is focused while
  # it has no windows, launch its app.
  autoLaunch = {
    S = kitty;
    "1" = firefox;
    "2" = "${firefox} https://discord.com/channels/@me https://web.whatsapp.com https://mail.google.com";
    "3" = "${firefox} https://calendar.google.com https://tasks.google.com https://contacts.google.com";
    "4" = ''${kitty} /bin/zsh -c "${tmux} a || ${tmux} new-session -s home"'';
    "5" = "${firefox} https://github.com https://gitea.lightjack.de";
  };

  onWorkspaceChange = pkgs.writeShellScript "aerospace-workspace-change" ''
    ws="$AEROSPACE_FOCUSED_WORKSPACE"
    ${sketchybar} --trigger aerospace_workspace_change FOCUSED_WORKSPACE="$ws" &

    case "$ws" in
    ${lib.concatStrings (
      lib.mapAttrsToList (name: cmd: ''
        ${lib.escapeShellArg name}) cmd=${lib.escapeShellArg cmd} ;;
      '') autoLaunch
    )}
      *) exit 0 ;;
    esac

    [ "$(${aerospace} list-windows --workspace "$ws" --count)" = 0 ] || exit 0

    # Don't launch twice if the workspace is re-focused before the window shows up.
    lock="''${TMPDIR:-/tmp}/aerospace-autolaunch-$ws"
    now=$(date +%s)
    if [ -f "$lock" ] && [ $((now - $(cat "$lock"))) -lt 10 ]; then exit 0; fi
    echo "$now" > "$lock"

    eval "$cmd" >/dev/null 2>&1 &
  '';

  # Workspace numbering as in hypr: 1-10 on 1..0, 11-20 on F1..F10, and with
  # alt: 21-30 on 1..0, 31-40 on F1..F10.
  digitWs = lib.genAttrs (map toString (lib.range 1 9)) lib.id // { "0" = "10"; };
  fWs = lib.listToAttrs (
    map (i: lib.nameValuePair "f${toString i}" (toString (10 + i))) (lib.range 1 10)
  );
  altDigitWs = lib.mapAttrs' (k: v: lib.nameValuePair "alt-${k}" (toString (20 + lib.toInt v))) digitWs;
  altFWs = lib.mapAttrs' (k: v: lib.nameValuePair "alt-${k}" (toString (20 + lib.toInt v))) fWs;

  bindWs =
    prefix: cmd: wsMap:
    lib.mapAttrs' (key: ws: lib.nameValuePair "${prefix}${key}" "${cmd} ${ws}") wsMap;

  directions = {
    h = "left";
    j = "down";
    k = "up";
    l = "right";
    left = "left";
    down = "down";
    up = "up";
    right = "right";
  };
  bindDirs =
    prefix: f: lib.mapAttrs' (key: dir: lib.nameValuePair "${prefix}${key}" (f dir)) directions;

  # hypr/keymaps/universal-keymap.lua - active in every mode, like in Hyprland.
  universal = {
    "${wm}-b" = "exec-and-forget ${firefox} --new-window";
    "${wm}-q" = "exec-and-forget ${kitty}";
    "${wm}-e" = "exec-and-forget open ~";
    "${wm}-shift-f" = "layout floating tiling";
    "${wm}-f" = "fullscreen";
    "${wm}-c" = "close";
    "${wm}-shift-c" = "exec-and-forget kill -9 $(${aerospace} list-windows --focused --format '%{app-pid}')";
    "${wm}-shift-m" = ''exec-and-forget osascript -e 'tell application "System Events" to log out' '';
    # Locks when "Require password after screen saver begins or display is
    # turned off" is set to "Immediately" (System Settings -> Lock Screen).
    "${wm}-backslash" = "exec-and-forget pmset displaysleepnow";
    # Area screenshot to Shottr's editor (hypr: Print -> grim | satty).
    "${wm}-p" = "exec-and-forget open -g shottr://grab/area";

    # Previous / next workspace.
    "${wm}-h" = "workspace prev";
    "${wm}-l" = "workspace next";
    "${wm}-left" = "workspace prev";
    "${wm}-right" = "workspace next";

    # Scratchpad (hypr: special:magic).
    "${wm}-s" = "workspace --auto-back-and-forth S";
    "${wm}-shift-s" = "move-node-to-workspace S";

    # Submaps.
    "${wm}-r" = enterMode "resize";
    "${wm}-m" = enterMode "move";
    "${wm}-w" = enterMode "workspace";
  }
  // bindDirs "${wm}-shift-" (dir: "focus ${dir}")
  // bindWs "${wm}-" "workspace" (digitWs // fWs)
  // bindWs "${wm}-shift-" "move-node-to-workspace" (digitWs // fWs);

  leaveMode = {
    esc = enterMode "main";
  };

  resizeBy = {
    left = "width -50";
    right = "width +50";
    up = "height -50";
    down = "height +50";
  };
in
{
  programs.aerospace = {
    enable = true;
    launchd.enable = true;

    settings = {
      default-root-container-layout = "tiles";
      default-root-container-orientation = "auto";
      enable-normalization-flatten-containers = true;
      enable-normalization-opposite-orientation-for-nested-containers = true;
      accordion-padding = 30;
      key-mapping.preset = "qwerty";

      # Undo macOS "hide app" (Cmd+H): hidden windows confuse tiling.
      automatically-unhide-macos-hidden-apps = true;
      on-focused-monitor-changed = [ "move-mouse monitor-lazy-center" ];
      exec-on-workspace-change = [
        "/bin/bash"
        "-c"
        "${onWorkspaceChange}"
      ];

      # hypr: gaps_in = 2, gaps_out = 4; the top leaves room for SketchyBar.
      gaps = {
        inner.horizontal = 2;
        inner.vertical = 2;
        outer.left = 4;
        outer.right = 4;
        outer.bottom = 4;
        outer.top = 36;
      };

      on-window-detected = [
        {
          # hypr: floatSatty
          "if".app-id = "cc.ffitch.shottr";
          run = "layout floating";
        }
      ];

      mode.main.binding = universal;

      mode.resize.binding =
        universal
        // leaveMode
        // bindDirs "" (dir: "resize ${resizeBy.${dir}}");

      mode.move.binding =
        universal
        // leaveMode
        // bindDirs "" (dir: "move ${dir}")
        // bindWs "" "move-node-to-workspace" (digitWs // fWs // altDigitWs // altFWs);

      mode.workspace.binding =
        universal
        // leaveMode
        // bindWs "" "workspace" (digitWs // fWs // altDigitWs // altFWs)
        // bindWs "shift-" "move-node-to-workspace" (digitWs // fWs // altDigitWs // altFWs)
        // {
          h = "workspace prev";
          l = "workspace next";
          left = "workspace prev";
          right = "workspace next";
          shift-h = "move-node-to-workspace prev";
          shift-l = "move-node-to-workspace next";
          shift-left = "move-node-to-workspace prev";
          shift-right = "move-node-to-workspace next";
        };
    };
  };
}
