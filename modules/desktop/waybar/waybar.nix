# waybar.nix

{
    flake.modules.homeManager.waybar = { pkgs, ... }: {
        programs.waybar.enable = true;
        xdg.configFile."waybar/config.jsonc".source = ./config.jsonc;
        xdg.configFile."waybar/style.css".source = ./style.css;
        xdg.configFile."waybar/media".source = ./media;

        home.packages = with pkgs; [
            python3
            playerctl
            nerd-fonts.jetbrains-mono
        ];

        fonts.fontconfig.enable = true;
    };
}
