{ pkgs, lib, ... }:
{
  home.packages = (
    with pkgs;
    [
      claude-code
      antigravity-cli
      fastfetch
      figlet
      fio
      github-cli
      hexedit
      htop
      inetutils
      lolcat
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
    # Linux-only tools (no macOS build in nixpkgs).
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      dmidecode
      inotify-tools
      lshw
    ]
  );
}
