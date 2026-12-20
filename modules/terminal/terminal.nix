{
    flake.modules.homeManager.terminal = { pkgs, lib, ... }: {
        home.packages = with pkgs; [
            tmux
            starship
            neovim

            gcc
            tree-sitter
            ripgrep
            fd

            lua-language-server
            bash-language-server
            pyright
            ruff
            gopls
            clang-tools
            typescript-language-server
            vscode-langservers-extracted
            yaml-language-server
            jdt-language-server
            nixd
            nixfmt
            stylua
        ];
        xdg.configFile."starship.toml".source = ./starship.toml;
        xdg.configFile."starship-tty.toml".source = ./starship-tty.toml;
        xdg.configFile."tmux/flat.conf".source = ./flat.conf;
        xdg.configFile."tmux/keys.sh".source = ./keys.sh;
        xdg.configFile."tmux/plugins.conf".text =
            lib.concatMapStrings (plugin: "run-shell ${plugin.rtp}\n") (with pkgs.tmuxPlugins; [
                vim-tmux-navigator
                resurrect
                yank
                tmux-sessionx
                (tmux-thumbs.override {
                    thumbs = pkgs.thumbs.overrideAttrs (old: {
                        patches = (old.patches or [ ]) ++ [ ./thumbs-dim.patch ];
                    });
                })
                open
                extrakto
                continuum
            ]);
        xdg.configFile."nvim/init.lua".source = ./init.lua;
        xdg.configFile."nvim/lua/statusline.lua".source = ./lua/statusline.lua;
        home.file.".tmux.conf".source = ./tmux.conf;
    };
}
