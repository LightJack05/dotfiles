{ lib, ... }:

{
  # Show the username in the grml prompt in lime green instead of grml's
  # default bold blue. Root keeps grml's red.
  # Ordered after zsh.nix's mkAfter (1500) so it wins over prompt-colors.zsh.
  programs.zsh.initContent = lib.mkOrder 1600 ''
    if (( EUID != 0 )); then
      zstyle ':prompt:grml(|-large|-chroot):*:items:user' pre '%B%F{118}'
    fi
  '';
}
