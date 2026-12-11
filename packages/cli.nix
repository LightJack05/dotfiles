{ pkgs, ... }:
{
  home.packages = (
    with pkgs;
    [
      claude-code
      antigravity-cli
      dmidecode
      fastfetch
      figlet
      fio
      github-cli
      hexedit
      htop
      inetutils
      inotify-tools
      lolcat
      lshw
      mtr
      ollama
      podman
      podman-compose
      progress
      rclone
      restic
      squashfsTools
      stow
      tea
    ]
  );
}
