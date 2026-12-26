{ butze, ... }:
{
    home.packages = [
        butze
    ];

    xdg.configFile = {
        "butze/config.yaml".source = ./config.yaml;
    };

    home.file.".config/butze/images" = {
        enable = true;
        source = ./images;
        recursive = true;
    };
}
