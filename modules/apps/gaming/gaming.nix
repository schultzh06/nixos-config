{
    flake.modules.nixos.gaming = { pkgs, ... }: {
        programs.steam = {
            enable = true;
            remotePlay.openFirewall = true;
            localNetworkGameTransfers.openFirewall = true;
            extraCompatPackages = [ pkgs.proton-ge-bin ];

            gamescopeSession = {
                enable = true;
                args = [
                    "--prefer-output"
                    "HDMI-A-1,DP-1"
                ];
                steamArgs = [
                    "-gamepadui"
                    "-steamos3"
                    "-pipewire-dmabuf"
                ];
            };

            extraPackages = [
                # Switch to desktop shim
                (pkgs.writeShellScriptBin "steamos-session-select" ''
                    exec steam -shutdown
                '')

                # Stop steam from checking for os updates
                (pkgs.writeTextFile {
                    name = "steamos-update-stub";
                    destination = "/bin/steamos-polkit-helpers/steamos-update";
                    executable = true;
                    text = ''
                        #!/bin/sh
                        exit 7
                    '';
                })
            ];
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

        xdg.configFile."MangoHud/MangoHud.conf".source = ./MangoHud.conf;

        home.packages = with pkgs; [
            protonplus
            discord
            vacuum-tube
        ];
    };
}
