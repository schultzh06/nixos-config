{
    flake.modules.nixos.zsh = { pkgs, ... }: {
        programs.zsh.enable = true;
        users.users.schultzh.shell = pkgs.zsh;
    };

    flake.modules.homeManager.zsh = { pkgs, config, ... }: {
        programs.zsh = {
            enable = true;
            autosuggestion.enable = true;
            syntaxHighlighting.enable = true;
            history = {
                path = "${config.home.homeDirectory}/.histfile";
                size = 10000;
                save = 10000;
            };
            initContent = builtins.readFile ./init.zsh;
        };

        programs.fzf.enable = true;
        programs.zoxide = {
            enable = true;
            options = [ "--cmd cd" ];
        };

        home.packages = with pkgs; [
            eza
            bat
            fastfetch
            fortune
            jq
        ];
    };
}
