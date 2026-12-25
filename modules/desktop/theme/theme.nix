{
    flake.modules.homeManager.theme = { config, pkgs, lib, ... }:
    let
        link = config.lib.file.mkOutOfStoreSymlink;
        repo = "${config.home.homeDirectory}/nixos/modules/desktop/theme";
        gen = "${config.xdg.configHome}/theme/generated";
    in {
        xdg.configFile = {
            "theme/theme" = {
                source = ./theme;
                executable = true;
            };
            "theme/picker.ini".source = ./picker.ini;
            "theme/palettes".source = link "${repo}/palettes";
            "theme/templates".source = link "${repo}/templates";

            "labwc/themerc-override".source = link "${gen}/labwc";
            "swaylock/config".source = link "${gen}/swaylock";
            "wob/wob.ini".source = link "${gen}/wob.ini";
            "yazi/theme.toml".source = link "${gen}/yazi-theme.toml";
            "fastfetch/config.jsonc".source = link "${gen}/fastfetch.jsonc";
            "starship.toml".source = link "${gen}/starship.toml";
            "cava/themes/current".source = link "${gen}/cava";
        };

        home.packages = with pkgs; [
            python3
            glib
            procps
        ];

        home.activation.theme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
            name=$(cat "${config.xdg.configHome}/theme/current" 2>/dev/null || echo carbonfox)
            run env THEME_NO_RELOAD=1 ${pkgs.python3}/bin/python3 "${config.xdg.configHome}/theme/theme" "$name"
        '';
    };
}
