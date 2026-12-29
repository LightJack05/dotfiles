{
    inputs = {
        nixpkgs = {
            url = "github:NixOS/nixpkgs";
        };
        dotfiles = {
            url = "github:LightJack05/dotfiles";
        };
        nixos-config = {
            url = "github:LightJack05/nixos-config";
            inputs.nixpkgs.follows = "nixpkgs";
            inputs.dotfiles.follows = "dotfiles";
        };

    };

    outputs =
        {
            self,
            nixos-config,
            ...
        }:
        {
            nixosConfigurations.butze = nixos-config.nixosConfigurations.butze-headless;
        };
}
