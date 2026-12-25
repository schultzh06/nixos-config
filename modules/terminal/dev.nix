{ inputs, ... }: {
    flake.modules.nixos.dev = {
        programs.nix-ld.enable = true;
    };

    flake.modules.homeManager.dev = { pkgs, ... }: {
        home.packages = with pkgs; [
            inputs.claude-code-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
            vscode
            nodejs
            pnpm
            go
            uv
            just
            zip
            unzip
            rsync
            cmatrix
        ];

        programs.gh.enable = true;
        programs.direnv = {
            enable = true;
            nix-direnv.enable = true;
        };
    };
}
