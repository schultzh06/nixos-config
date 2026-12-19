# mango.nix
# Contains the compositor, config, scripts, and screenshot/clip tools.

{ inputs, ... }: {
    flake.modules.nixos.mango = { pkgs, config, ... }: {
        imports = [ inputs.mango.nixosModules.mango ];

        programs.mango.enable = true;

        environment.systemPackages = with pkgs; [
            kitty
        ];
    };

    flake.modules.homeManager.mango = { pkgs, ... } {
        xdg.configFile."mango/config.conf".source = ./mango.conf;
        home.packages = with pkgs; [
            grim
            slurp
            satty
            cliphist
            wl-clipboard
        ]
    };
}
