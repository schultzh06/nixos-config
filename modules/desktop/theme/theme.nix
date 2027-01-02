{
    flake.modules.homeManager.theme = { config, pkgs, lib, ... }:
    let
        link = config.lib.file.mkOutOfStoreSymlink;
        repo = "${config.home.homeDirectory}/nixos/modules/desktop/theme";
        gen = "${config.xdg.configHome}/theme/generated";
        # The profile's name is random: after a fresh install, look it up in about:profiles.
        librewolf = "librewolf/librewolf/vm2c06vc.default/chrome";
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
            "yazi/theme.toml".source = link "${gen}/yazi-theme.toml";
            "fastfetch/config.jsonc".source = link "${gen}/fastfetch.jsonc";
            "starship.toml".source = link "${gen}/starship.toml";
            "cava/themes/current".source = link "${gen}/cava";
            "${librewolf}/userChrome.css".source = link "${gen}/librewolf-chrome.css";
            "${librewolf}/userContent.css".source = link "${gen}/librewolf-content.css";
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
