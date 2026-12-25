{
    flake.modules.homeManager.productivity = { pkgs, ... }: {
        home.packages = with pkgs; [
            libreoffice
            obsidian
        ];
    };
}
