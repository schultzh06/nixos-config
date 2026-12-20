{
    flake.modules.nixos.gtk = {
        programs.dconf.enable = true;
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
                @import 'libadwaita.css';
                @import 'colors.css';
            '';
        };

        xdg.configFile."gtk-3.0/colors.css".source = ./colors.css;
        xdg.configFile."gtk-4.0/colors.css".source = ./colors.css;
        xdg.configFile."gtk-4.0/libadwaita.css".source = ./libadwaita.css;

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
