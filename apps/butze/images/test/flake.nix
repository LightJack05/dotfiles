{
    inputs = {
        nixpkgs = {
            url = "github:NixOS/nixpkgs";
        };
        dotfiles = {
            url = "git+file:///home/LightJack05/dotfiles";
        };
        nixos-config = {
            url = "git+file:///home/LightJack05/source/github.com/LightJack05/nixos-config";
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
            nixosConfigurations.butze = nixos-config.nixosConfigurations.butze-default;
        };
}
