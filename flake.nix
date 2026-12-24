{
    description = "Home configuration";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        home-manager = {
            url = "github:nix-community/home-manager/master";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        nix-darwin = {
            url = "github:nix-darwin/nix-darwin/master";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        nixvim = {
            url = "github:nix-community/nixvim";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        tmux-git-finder = {
            url = "git+https://github.com/LightJack05/tmux-git-finder";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        tmux-sessionizer = {
            url = "git+https://github.com/LightJack05/tmux-sessionizer";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        tmux-scratchpad = {
            url = "git+https://github.com/LightJack05/tmux-scratchpad";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        tmux-nix-finder = {
            url = "git+https://github.com/LightJack05/tmux-nix-finder";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        tmux-git-cloner = {
            url = "git+https://github.com/LightJack05/tmux-git-cloner";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        hyprmonitormanager = {
            url = "git+https://github.com/LightJack05/hyprmonitormanager";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        snx = {
            url = "git+https://github.com/LightJack05/snx";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        # nixGL: run nix-built GPU apps against the host's GL/EGL drivers on
        # non-NixOS systems (Arch/Ubuntu/...). Only used on the standalone path.
        nixGL = {
            url = "github:nix-community/nixGL";
            inputs.nixpkgs.follows = "nixpkgs";
        };

    };

    outputs =
        inputs:
        let
            # Only used by the standalone (non-NixOS) path below.
            username = builtins.getEnv "USER";
            homeDirectory = builtins.getEnv "HOME";
            system = builtins.currentSystem;
            pkgs = inputs.nixpkgs.legacyPackages.${system};

            # Packaged helper scripts (each a standalone flake input above).
            tmuxScripts = {
                git-finder = inputs.tmux-git-finder.packages.${system}.default;
                sessionizer = inputs.tmux-sessionizer.packages.${system}.default;
                scratchpad = inputs.tmux-scratchpad.packages.${system}.default;
                nix-finder = inputs.tmux-nix-finder.packages.${system}.default;
                git-cloner = inputs.tmux-git-cloner.packages.${system}.default;
            };

            # snx: packaged from its own flake input (not in nixpkgs).
            snx = inputs.snx.packages.${system}.default;

            # hyprmonitormanager: packaged from its own flake input (not in nixpkgs).
            hyprmonitormanager = inputs.hyprmonitormanager.packages.${system}.default;

            mkHomeConfig =
                profile:
                inputs.home-manager.lib.homeManagerConfiguration {
                    pkgs = pkgs;
                    extraSpecialArgs = { inherit tmuxScripts snx hyprmonitormanager; };
                    modules = [
                        inputs.nixvim.homeModules.nixvim
                        profile
                        {
                            home.username = username;
                            home.homeDirectory = homeDirectory;
                        }
                        # nixGL only applies to non-NixOS Linux; on macOS
                        # config.lib.nixGL.wrap stays a no-op passthrough.
                        (pkgs.lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
                            targets.genericLinux.nixGL.packages = inputs.nixGL.packages;
                        })
                    ];
                };

            mkHomeModule =
                profile:
                { pkgs, ... }:
                let
                    sys = pkgs.stdenv.hostPlatform.system;
                in
                {
                    imports = [
                        inputs.nixvim.homeModules.nixvim
                        profile
                    ];
                    _module.args = {
                        tmuxScripts = {
                            git-finder = inputs.tmux-git-finder.packages.${sys}.default;
                            sessionizer = inputs.tmux-sessionizer.packages.${sys}.default;
                            scratchpad = inputs.tmux-scratchpad.packages.${sys}.default;
                            nix-finder = inputs.tmux-nix-finder.packages.${sys}.default;
                            git-cloner = inputs.tmux-git-cloner.packages.${sys}.default;
                        };
                        snx = inputs.snx.packages.${sys}.default;
                        hyprmonitormanager = inputs.hyprmonitormanager.packages.${sys}.default;
                    };
                };

            # nix-darwin (system level, run as root via sudo): home-manager is
            # included as a module, so one `darwin-rebuild switch` applies both.
            # The user is taken from the environment like the standalone path;
            # under sudo that is SUDO_USER.
            darwinUser =
                let
                    sudoUser = builtins.getEnv "SUDO_USER";
                in
                if sudoUser != "" then sudoUser else username;

            mkDarwinConfig =
                profile:
                inputs.nix-darwin.lib.darwinSystem {
                    specialArgs = { inherit darwinUser; };
                    modules = [
                        ./darwin/configuration.nix
                        inputs.home-manager.darwinModules.home-manager
                        { home-manager.users.${darwinUser} = mkHomeModule profile; }
                    ];
                };
        in
        {
            darwinConfigurations.macos = mkDarwinConfig ./profiles/macos.nix;
            darwinConfigurations.macos-desktop = mkDarwinConfig ./profiles/macos-desktop.nix;

            # `nix run .#darwin-rebuild` (used by apply.sh) - pinned by flake.lock.
            packages.aarch64-darwin.darwin-rebuild =
                inputs.nix-darwin.packages.aarch64-darwin.darwin-rebuild;

            homeModules.desktop = mkHomeModule ./profiles/desktop.nix;
            homeModules.headless = mkHomeModule ./profiles/headless.nix;
            homeModules.minimal = mkHomeModule ./profiles/minimal.nix;
            homeModules.macos = mkHomeModule ./profiles/macos.nix;
            homeModules.macos-desktop = mkHomeModule ./profiles/macos-desktop.nix;

            homeConfigurations.desktop = mkHomeConfig ./profiles/desktop.nix;
            homeConfigurations.headless = mkHomeConfig ./profiles/headless.nix;
            homeConfigurations.minimal = mkHomeConfig ./profiles/minimal.nix;
            homeConfigurations.macos = mkHomeConfig ./profiles/macos.nix;
            homeConfigurations.macos-desktop = mkHomeConfig ./profiles/macos-desktop.nix;
        };

}
