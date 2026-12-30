{ pkgs, lib, config, ... }:

let
  home = config.home.homeDirectory;
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  androidHome = if isLinux then "${home}/Android/Sdk" else "${home}/Library/Android/sdk";
in
{
  home.sessionVariables = {
    ANDROID_HOME = androidHome;
    NIXPKGS_ALLOW_UNFREE = "1";
  }
  // lib.optionalAttrs isLinux {
    JAVA_HOME = "/usr/lib/jvm/default"; # system JDK, not nix-managed
  };

  home.sessionPath = [
    "${home}/.dotnet/tools"
    "${home}/go/bin"
    "${androidHome}/cmdline-tools/latest/bin"
    "${androidHome}/platform-tools"
    "${androidHome}/emulator"
  ];

  # Tools the aliases below call.
  home.packages = with pkgs; [
    fastfetch # neofetch
    lolcat # help
  ];

  programs.zsh = {
    enable = true;

    # getconf works on both Linux and macOS (which has no nproc).
    envExtra = ''
      export MAKEFLAGS="-j$(getconf _NPROCESSORS_ONLN)"
    '';

    # grml runs its own compinit, so we don't let home-manager also run one.
    enableCompletion = false;

    shellAliases = {
      bz = "butze";
      nv = "nvim";
      vim = "nvim";
      v = "vim";
      neofetch = "fastfetch";
      m = "make";
      g = "git";
      c = "clear";
      p = "popd";
      k = "kubectl";
      mc = "mcli";
      help = "echo 'There is no escape for you, mortal!' | lolcat";

      fa = "tmux new -d -s";

      nix-shell = "nix-shell --run zsh";
      nix-develop = "nix develop --command zsh";
    };

    initContent = lib.mkMerge [
      # Before everything else. grml owns the prompt, keybindings and completion.
      (lib.mkBefore ''
        if [ -e /etc/profile.d/nix.sh ]; then
          . /etc/profile.d/nix.sh
        elif [ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
          # macOS / multi-user installs without /etc/profile.d
          . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
        fi

        # grml runs compinit, so fpath must be complete first. XDG_DATA_DIRS
        # covers ~/.nix-profile and the active `nix develop` shell.
        typeset -U fpath
        for _d in ''${(s.:.)XDG_DATA_DIRS}; do
          [[ -d $_d/zsh/site-functions ]] && fpath+=$_d/zsh/site-functions
        done
        unset _d

        source ${pkgs.grml-zsh-config}/etc/zsh/zshrc
      '')

      # After grml is loaded, so grml_theme_add_token exists.
      (lib.mkAfter ''
        source ${./prompt-colors.zsh}

        function nix_shell_prompt () {
          if [[ -n "$IN_NIX_SHELL" ]]; then
            REPLY="[%F{''${my_prompt_colors[nix-shell]:-cyan}}NIX%f] "
          else
            REPLY=""
          fi
        }

        if (( ''${+functions[grml_theme_add_token]} )); then
          grml_theme_add_token nix-shell -f nix_shell_prompt ''' '%f'
          zstyle ':prompt:grml:left:setup' items rc change-root user at host path vcs nix-shell percent
          zstyle ':prompt:grml-large:left:setup' items rc jobs history shell-level change-root time date newline user at host path vcs nix-shell percent
          zstyle ':prompt:grml-chroot:left:setup' items grml-chroot user at host path nix-shell percent
        fi

        # Their packages ship no completions.
        if (( ''${+commands[kubectl]} )); then source <(kubectl completion zsh); fi
        if (( ''${+commands[podman]} )); then source <(podman completion zsh); fi
      '')
    ];
  };
}
