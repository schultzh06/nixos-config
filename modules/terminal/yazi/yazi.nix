{
    flake.modules.homeManager.yazi = { pkgs, ... }: {
        programs.yazi.enable = true;

        xdg.configFile."yazi/yazi.toml".source = ./yazi.toml;

        home.packages = with pkgs; [
            imv
            papers
            zathura
            celluloid
            mpv
        ];
    };
}
