# mango.nix
# Contains the compositor, config, scripts, and screenshot/clip tools.

{ inputs, ... }: {
    flake.modules.nixos.mango = { pkgs, ... }: {
        imports = [ inputs.mango.nixosModules.mango ];

        programs.mango.enable = true;
    };

    flake.modules.homeManager.mango = { pkgs, ... }: {
        xdg.configFile."mango" = {
            source = ./files;
            recursive = true;
        };

        home.packages = with pkgs; [
            grim
            slurp
            still
            satty
            cliphist
            wl-clipboard
            jq
            libnotify
            playerctl
            swaybg
        ];
    };
}
