# fuzzel.nix
{
    flake.modules.homeManager.fuzzel = { pkgs, ... }: {
        programs.fuzzel.enable = true;

        xdg.configFile."fuzzel/fuzzel.ini".source = ./fuzzel.ini;

        home.packages = with pkgs; [
            kitty
        ];

    };
}
