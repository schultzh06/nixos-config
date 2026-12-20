{
    flake.modules.homeManager.fastfetch = { pkgs, ... }: {
        home.packages = with pkgs; [
            fastfetch
            python3
        ];

        xdg.configFile."fastfetch" = {
            source = ./files;
            recursive = true;
        };
    };
}
