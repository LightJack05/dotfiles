{ pkgs, ... }:

{
    home.file.".gitconfig".source = ./.gitconfig;
    home.packages = with pkgs; [
        git
        # Credential helpers called from .gitconfig
        github-cli # github.com, gist.github.com
        tea # gitea.lightjack.de
    ];
}
