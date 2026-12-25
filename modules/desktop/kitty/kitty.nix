{
    flake.modules.homeManager.kitty = { pkgs, ... }:
    let
        icon = pkgs.runCommand "kitty-icon.png" { nativeBuildInputs = [ pkgs.librsvg ]; } ''
            rsvg-convert -w 256 -h 256 ${./kitty.svg} -o $out
        '';
    in {
        home.packages = [ pkgs.kitty ];

        # For kitty's own windows, whatever their app id...
        xdg.configFile."kitty/kitty.app.png".source = icon;
        # ...and for launchers, ahead of the icon in kitty's package.
        xdg.dataFile."icons/hicolor/scalable/apps/kitty.svg".source = ./kitty.svg;
        xdg.dataFile."icons/hicolor/256x256/apps/kitty.png".source = icon;

        xdg.configFile."kitty/kitty.conf".source = ./kitty.conf;
        xdg.configFile."kitty/quick-access-terminal.conf".source = ./quick-access-terminal.conf;
    };
}
