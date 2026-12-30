# Color overrides for the grml prompt.
# Values: a color name, 0-255 or '#rrggbb'. Empty keeps the default.
typeset -gA my_prompt_colors=(
  rc            '#4A9FFF'  # exit code of a failed command
  change-root   ''
  user          '#4A9FFF'  # not applied to root, which stays red
  at            ''
  host          ''
  path          ''
  git-brackets  '#4A9FFF'
  git-branch    '#00FFFF'
  git-action    '#00FFFF'  # rebase, merge, ...
  nix-shell     '#00FFFF'
  percent       ''
)

# Distro-specific overrides, by ID from /etc/os-release, or macos. These win over the
# colors above; list only what differs, e.g. arch) my_prompt_colors+=( host 39 ) ;;
case "$([[ $OSTYPE == darwin* ]] && print macos || { . /etc/os-release 2>/dev/null && print -r -- "$ID" })" in
  arch)   my_prompt_colors+=( ) ;;
  debian) my_prompt_colors+=( ) ;;
  ubuntu) my_prompt_colors+=( ) ;;
  nixos)  my_prompt_colors+=( ) ;;
  macos)  my_prompt_colors+=( ) ;;
esac

# Apply them. nix-shell is colored by its own token function in zsh.nix.
if [[ $TERM != dumb ]] && (( ${+grml_prompt_pre_default} )); then
  () {
    local item color
    for item color in "${(@kv)my_prompt_colors}"; do
      [[ -z $color || $item == (git-*|nix-shell) ]] && continue
      [[ $item == user ]] && (( EUID == 0 )) && continue
      zstyle ":prompt:grml(|-large|-chroot):*:items:$item" pre "${grml_prompt_pre_default[$item]}%F{$color}"
      zstyle ":prompt:grml(|-large|-chroot):*:items:$item" post "%f${grml_prompt_post_default[$item]}"
    done

    # grml's own git formats, with the colors swapped in.
    local br="%F{${my_prompt_colors[git-brackets]:-magenta}}"
    local branch="%F{${my_prompt_colors[git-branch]:-green}}%b"
    local action="%F{${my_prompt_colors[git-action]:-red}}%a"
    grml_vcs_coloured_formats[format]="$br(%f%s$br)%F{yellow}-$br""[$branch$br]%f "
    grml_vcs_coloured_formats[actionformat]="$br(%f%s$br)%F{yellow}-$br""[$branch%F{yellow}|$action$br]%f "
    grml_vcs_info_set_formats coloured
  }
fi
