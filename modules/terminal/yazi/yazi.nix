{
    flake.modules.homeManager.yazi = { pkgs, ... }: {
        programs.yazi.enable = true;

        xdg.configFile."yazi/yazi.toml".source = ./yazi.toml;
        xdg.configFile."yazi/theme.toml".source = ./theme.toml;
        xdg.configFile."yazi/yazi.tmTheme".source = ./yazi.tmTheme;

        home.packages = with pkgs; [
            imv
            papers
            zathura
            celluloid
            mpv
        ];
    };
}
