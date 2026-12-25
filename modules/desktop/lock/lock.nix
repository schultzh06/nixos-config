{
    flake.modules.nixos.lock = {
        # Checks the password for swaylock and for Quickshell's lock screen.
        security.pam.services.swaylock = { };
    };

    flake.modules.homeManager.lock = { pkgs, ... }: {
        home.packages = with pkgs; [
            swaylock
            swayidle
            (writeScriptBin "lock" (builtins.readFile ./lock))
        ];

        xdg.configFile."swayidle/config".source = ./swayidle;
    };
}
