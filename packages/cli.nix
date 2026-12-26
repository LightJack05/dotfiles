{ pkgs, lib, ... }:
{
  home.packages = (
    with pkgs;
    [
      claude-code
      antigravity-cli
      figlet
      fio
      hexedit
      htop
      inetutils
      mtr
      ollama
      podman
      podman-compose
      progress
      rclone
      restic
      squashfsTools
      stow
    ]
    # Linux-only tools (no macOS build in nixpkgs).
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      dmidecode
      inotify-tools
      lshw
    ]
  );
}
