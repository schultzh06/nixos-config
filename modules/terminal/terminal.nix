{
    flake.modules.homeManager.terminal = { pkgs, ... }: {
        home.packages = with pkgs; [
            tmux
            starship
            neovim
        ];
        xdg.configFile."starship.toml".source = ./starship.toml;
        xdg.configFile."starship-tty.toml".source = ./starship-tty.toml;
        xdg.configFile."tmux/flat.conf".source = ./flat.conf;
        xdg.configFile."tmux/keys.sh".source = ./keys.sh;
        xdg.configFile."nvim/init.lua".source = ./init.lua;
        xdg.configFile."nvim/lua/statusline.lua".source = ./lua/statusline.lua;
        home.file.".tmux.conf".source = ./tmux.conf;
    };
}
