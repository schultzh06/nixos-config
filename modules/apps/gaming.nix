{
    flake.modules.nixos.gaming = { pkgs, ... }: {
        programs.steam = {
            enable = true;
            remotePlay.openFirewall = true;
            localNetworkGameTransfers.openFirewall = true;
            gamescopeSession.enable = true;
            extraCompatPackages = [ pkgs.proton-ge-bin ];
        };

        programs.gamemode.enable = true;
        programs.gamescope = {
            enable = true;
            capSysNice = true;
        };

        boot.kernelPackages = pkgs.linuxPackages_latest;
    };

    flake.modules.homeManager.gaming = { pkgs, ... }: {
        programs.mangohud.enable = true;
        home.packages = with pkgs; [
            protonplus
            discord
        ];
    };
}
