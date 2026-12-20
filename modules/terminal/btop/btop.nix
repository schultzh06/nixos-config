{
    flake.modules.homeManager.btop = { pkgs, ... }: {
        home.packages = [ pkgs.btop-rocm ];

        xdg.configFile."btop/btop.conf".source = ./btop.conf;
        xdg.configFile."btop/themes/carbonfox.theme".source = ./carbonfox.theme;
    };
}
