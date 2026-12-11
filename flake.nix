{
  description = "Home configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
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
    inputs@{
      nixpkgs,
      home-manager,
      nixvim,
      ...
    }:
    let
      # Only used by the standalone (non-NixOS) path below.
      username = builtins.getEnv "USER";
      homeDirectory = builtins.getEnv "HOME";
      system = builtins.currentSystem;
      pkgs = nixpkgs.legacyPackages.${system};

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
    in
    {
      homeModules.desktop = ./profiles/desktop.nix;
      homeModules.headless = ./profiles/headless.nix;
      homeModules.minimal = ./profiles/minimal.nix;

      homeConfigurations.desktop = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit tmuxScripts snx hyprmonitormanager; };
        modules = [
          nixvim.homeModules.nixvim
          ./profiles/desktop.nix
          {
            home.username = username;
            home.homeDirectory = homeDirectory;
            targets.genericLinux.nixGL.packages = inputs.nixGL.packages;
          }
        ];
      };

      homeConfigurations.headless = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit tmuxScripts snx hyprmonitormanager; };
        modules = [
          nixvim.homeModules.nixvim
          ./profiles/headless.nix
          {
            home.username = username;
            home.homeDirectory = homeDirectory;
            targets.genericLinux.nixGL.packages = inputs.nixGL.packages;
          }
        ];
      };

      homeConfigurations.minimal = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit tmuxScripts snx hyprmonitormanager; };
        modules = [
          nixvim.homeModules.nixvim
          ./profiles/minimal.nix
          {
            home.username = username;
            home.homeDirectory = homeDirectory;
            targets.genericLinux.nixGL.packages = inputs.nixGL.packages;
          }
        ];
      };
    };
}
