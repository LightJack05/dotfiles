{
  pkgs,
  lib,
  hyprmonitormanager,
  ...
}:

let
  configsDir = ./configs;

  # All files under ./configs, as relative paths.
  collect =
    dir: prefix:
    lib.concatLists (
      lib.mapAttrsToList (
        name: type:
        let
          rel = if prefix == "" then name else "${prefix}/${name}";
        in
        if type == "directory" then collect (dir + "/${name}") rel else [ rel ]
      ) (builtins.readDir dir)
    );

  files = collect configsDir "";
in
{
  # Linked one by one so the directory stays writable: configs for new monitor
  # combinations are generated there. Copy them to ./configs to share them.
  xdg.configFile = lib.listToAttrs (
    map (rel: {
      name = "hyprmonitormanager/configs/${rel}";
      value.source = configsDir + "/${rel}";
    }) files
  );

  home.packages = [
    hyprmonitormanager
    pkgs.nwg-displays
  ];

  systemd.user.services.hyprmonitormanager = {
    Unit = {
      Description = "Monitor configuration manager for Hyprland";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      ConditionEnvironment = "HYPRLAND_INSTANCE_SIGNATURE";
    };
    Service.ExecStart = "${lib.getExe' hyprmonitormanager "hyprmonitormanager"} daemon";
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
