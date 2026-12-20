{
    flake.modules.nixos.dev = {
        programs.nix-ld.enable = true;
    };

    flake.modules.homeManager.dev = { pkgs, ... }: {
        home.packages = with pkgs; [
            claude-code
            vscode
            nodejs
            pnpm
            go
            uv
            just
            zip
            unzip
            rsync
        ];

        programs.gh.enable = true;
        programs.direnv = {
            enable = true;
            nix-direnv.enable = true;
        };
    };
}
