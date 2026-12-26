{ ... }:

{
  # Show the username in the grml prompt in lime green instead of grml's
  # default bold blue. Root keeps grml's red.
  programs.zsh.initContent = ''
    if (( EUID != 0 )); then
      zstyle ':prompt:grml(|-large|-chroot):*:items:user' pre '%B%F{118}'
    fi
  '';
}
