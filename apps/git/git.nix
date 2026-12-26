{ pkgs, ... }:

{
    home.file.".gitconfig".source = ./.gitconfig;
    home.packages = [
        pkgs.git
    ];
}
