{ inputs, ... }: {
    flake.modules.nixos.home-manager = {
        imports = [ inputs.home-manager.nixosModules.home-manager ];

        home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;

            users.schultzh = {
                home.stateVersion = "26.11";
            };
        };
    };
}
