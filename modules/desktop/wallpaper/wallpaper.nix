{
    flake.modules.homeManager.wallpaper = { pkgs, ... }: {
        home.packages = [ pkgs.swaybg ];

        home.file."Pictures/wallpapers/wp-carbonfox.png".source = ./wp-carbonfox.png;
        xdg.configFile."theme/generated/wallpaper".text = "wp-carbonfox.png\n";
    };
}
