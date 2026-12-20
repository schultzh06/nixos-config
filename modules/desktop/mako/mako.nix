{
    flake.modules.homeManager.mako = { pkgs, ... }: {
        services.mako.enable = true;
        xdg.configFile."mako/config".source = ./config;

        home.packages = with pkgs; [
            libnotify
        ];
    };
}
