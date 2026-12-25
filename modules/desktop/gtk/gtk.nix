{
    flake.modules.nixos.gtk = { pkgs, ... }:
    let
        # Makes running GTK 3 apps (and Brave) reload colors.css when it changes.
        # Only the library is copied, to avoid pulling in KDE's dependencies.
        colorreload = pkgs.runCommand "colorreload-gtk-module" { } ''
            install -Dm755 -t $out/lib \
                ${pkgs.kdePackages.kde-gtk-config}/lib/gtk-3.0/modules/libcolorreload-gtk-module.so
        '';
    in {
        programs.dconf.enable = true;
        environment.sessionVariables.GTK_MODULES =
            "${colorreload}/lib/libcolorreload-gtk-module.so";
    };

    flake.modules.homeManager.gtk = { pkgs, ... }: {
        gtk = {
            enable = true;
            colorScheme = "dark";

            font = {
                name = "Inter";
                size = 10;
                package = pkgs.inter;
            };
            theme = {
                name = "Breeze";
                package = pkgs.kdePackages.breeze-gtk;
            };
            iconTheme = {
                name = "Papirus-Dark";
                package = pkgs.catppuccin-papirus-folders.override {
                    flavor = "mocha";
                    accent = "lavender";
                };
            };

            gtk3.extraCss = "@import 'colors.css';";
            gtk4.extraCss = ''
                @import '../theme/generated/gtk4.css';
                @import 'colors.css';
            '';
        };

        # Plasma replaces these with its own copies at login, and Home Manager
        # would refuse to overwrite them on the next rebuild.
        gtk.gtk2.force = true;
        xdg.configFile = {
            "gtk-3.0/gtk.css".force = true;
            "gtk-3.0/settings.ini".force = true;
            "gtk-4.0/gtk.css".force = true;
            "gtk-4.0/settings.ini".force = true;
        };

        home.pointerCursor = {
            enable = true;
            name = "Chicago95_Cursor_White";
            size = 24;
            gtk.enable = true;
            package = pkgs.stdenvNoCC.mkDerivation {
                pname = "chicago95-cursors";
                version = "3.0.1";
                src = pkgs.fetchFromGitHub {
                    owner = "grassmunk";
                    repo = "Chicago95";
                    rev = "5da19b8b1e2a886ebf6628403023d5fac3acc3ee";
                    hash = "sha256-8d9wrgoUwKvlEUJXF8E8tP0iNJlkWjbO4E5X0ZViZ8Y=";
                };
                installPhase = ''
                    mkdir -p $out/share/icons
                    cp -r Cursors/Chicago95_Cursor_White $out/share/icons/
                '';
            };
        };
    };
}
