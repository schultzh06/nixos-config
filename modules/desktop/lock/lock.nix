{
    flake.modules.nixos.lock = {
        security.pam.services.swaylock = { };
    };

    flake.modules.homeManager.lock = { pkgs, ... }: {
        home.packages = with pkgs; [
            swaylock
            swayidle
        ];

        xdg.configFile."swaylock/config".source = ./swaylock;
        xdg.configFile."swayidle/config".source = ./swayidle;
        xdg.configFile."swaylocl/lock.svg".source = ./lock.svg;
    };
}
