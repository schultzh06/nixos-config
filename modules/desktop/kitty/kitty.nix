{
    flake.modules.homeManager.kitty = { pkgs, ... }: {
        home.packages = [ pkgs.kitty ];
        xdg.configFile."kitty/kitty.conf".source = ./kitty.conf;
    };
}
