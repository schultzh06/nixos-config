{
    flake.modules.homeManager.polkit = { pkgs, ... }: {
        home.packages = [
            (pkgs.writeShellScriptBin "polkit-agent" ''
                exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1
            '')
        ];
    };
}
