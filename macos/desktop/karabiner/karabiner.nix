{ ... }:

# Media keys become keys that no keyboard has, for init.luau of OmniWM. As media
# keys, macOS would show its own sliders on top of the ones of the shell.
let
  # Right Option and Right Shift are only there to tell two directions apart.
  key = code: modifier: [
    {
      key_code = code;
      modifiers = [ modifier ];
    }
  ];
  up = "right_option";
  down = "right_shift";

  keys = [
    {
      to = key "f16" down;
      fn = "f1";
      media = [ "display_brightness_decrement" ];
    }
    {
      to = key "f16" up;
      fn = "f2";
      media = [ "display_brightness_increment" ];
    }
    {
      to = key "f17" down;
      fn = "f7";
      media = [
        "rewind"
        "scan_previous_track"
      ];
    }
    {
      to = key "f18" up;
      fn = "f8";
      media = [ "play_or_pause" ];
    }
    {
      to = key "f17" up;
      fn = "f9";
      media = [
        "fast_forward"
        "scan_next_track"
      ];
    }
    {
      to = key "f20" up;
      fn = "f10";
      media = [ "mute" ];
    }
    {
      to = key "f19" down;
      fn = "f11";
      media = [ "volume_decrement" ];
    }
    {
      to = key "f19" up;
      fn = "f12";
      media = [ "volume_increment" ];
    }
  ];
in
{
  macos.karabiner.extraRules = [
    {
      description = "Media keys -> F16 to F20 for the shell";
      manipulators = builtins.concatMap (
        entry:
        map (code: {
          type = "basic";
          from = {
            consumer_key_code = code;
            modifiers.optional = [ "caps_lock" ];
          };
          inherit (entry) to;
        }) entry.media
        ++ [
          # The function keys are real ones, with fn they are the media keys.
          {
            type = "basic";
            from = {
              key_code = entry.fn;
              modifiers.mandatory = [ "fn" ];
            };
            inherit (entry) to;
            conditions = [
              {
                type = "device_if";
                identifiers = [ { is_built_in_keyboard = true; } ];
              }
            ];
          }
        ]
      ) keys;
    }
  ];
}
