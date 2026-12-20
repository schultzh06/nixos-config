{
    flake.modules.nixos.audio = {
        security.rtkit.enable = true;

        services.pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
        };
    };

    flake.modules.homeManager.audio = { pkgs, ... }: {
        services.wob.enable = true;
        xdg.configFile."wob/wob.ini".source = ./wob.ini;

        home.packages = with pkgs; [
            wiremix
            playerctl
        ];
    };
}
