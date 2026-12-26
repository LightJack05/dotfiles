{
    inputs = {
        nixos-config.url = "github:LightJack05/nixos-config";
    };

    outputs =
        {
            self,
            nixos-config,
        }:
        {
            nixosConfigurations.butze = nixos-config.nixosConfigurations.butze-minimal;
        };
}
