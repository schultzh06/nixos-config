# quickshell.nix
# The desktop shell: a bottom bar in QML. The files in shell/ are linked straight
# from this repo and Quickshell reloads them on save, so changing them needs no
# rebuild. Colors come from ~/.config/theme (templates/quickshell.json).

{
    flake.modules.homeManager.quickshell = { config, pkgs, ... }: {
        home.packages = [ pkgs.quickshell ];

        xdg.configFile."quickshell".source = config.lib.file.mkOutOfStoreSymlink
            "${config.home.homeDirectory}/nixos/modules/desktop/quickshell/shell";
    };
}
