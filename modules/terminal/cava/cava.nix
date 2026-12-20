{
    flake.modules.homeManager.cava = { pkgs, ... }: {
        home.packages = [ pkgs.cava ];

        xdg.configFile."cava/config".source = ./config;
        xdg.configFile."cava/themes/carbonfox".source = ./carbonfox;
    };
}
