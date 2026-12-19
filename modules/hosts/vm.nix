{ inputs, config, ... }: {
    flake.nixosConfigurations.vm = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            config.flake.modules.nixos.base

            {
                networking.hostName = "vm";
                nixpkgs.hostPlatform = "x86_64-linux";
                system.stateVersion = "26.11";
            }
        ];
    };
}
