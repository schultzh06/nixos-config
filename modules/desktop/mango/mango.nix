# mango.nix
# Contains the compositor, config, scripts, and screenshot/clip tools.

{ inputs, ... }: {
    flake.modules.nixos.mango =
        { pkgs, ... }:
        let
            mangoInputs = inputs.mango.inputs;
            system = pkgs.stdenv.hostPlatform.system;

            # Fixes tinted right/bottom edges on blur. Remove once mango's scenefx has it.
            scenefx = mangoInputs.scenefx.packages.${system}.default.overrideAttrs (old: {
                patches = (old.patches or [ ]) ++ [
                    (pkgs.fetchpatch {
                        url = "https://github.com/wlrfx/scenefx/commit/0070ae510426d0e665d5785129b68f03c7264d62.patch";
                        hash = "sha256-J42vn4LgJJaGfWtTgaUNNer9qVPiqCRrVHUWOipaWbo=";
                    })
                ];
            });
        in
        {
            imports = [ inputs.mango.nixosModules.mango ];

            programs.mango = {
                enable = true;
                package = inputs.mango.packages.${system}.mango.override { inherit scenefx; };
            };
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
