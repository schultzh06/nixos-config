{ inputs, config, ... }: {
    flake.nixosConfigurations.vm = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            config.flake.modules.nixos.base
            config.flake.modules.nixos.mango
            config.flake.modules.nixos.home-manager
            config.flake.modules.nixos.zsh
            config.flake.modules.nixos.lock
            config.flake.modules.nixos.audio
            config.flake.modules.nixos.login

            {
                networking.hostName = "vm";
                nixpkgs.hostPlatform = "x86_64-linux";
                system.stateVersion = "26.11";

                home-manager.users.schultzh.imports = [
                    config.flake.modules.homeManager.mango
                    config.flake.modules.homeManager.waybar
                    config.flake.modules.homeManager.fuzzel
                    config.flake.modules.homeManager.mako
                    config.flake.modules.homeManager.fonts
                    config.flake.modules.homeManager.kitty
                    config.flake.modules.homeManager.terminal
                    config.flake.modules.homeManager.zsh
                    config.flake.modules.homeManager.lock
                    config.flake.modules.homeManager.audio
                    config.flake.modules.homeManager.yazi
                ];

                # Options here to make it play nice with graphics and actually draw correctly. Tested on arch-matx with full amd
                virtualisation.vmVariant.virtualisation = {
                    memorySize = 4096;
                    cores = 4;
                    qemu.options = [
                        "-vga none"
                        "-device virtio-vga-gl"
                        "-display gtk,gl=on,grab-on-hover=on"
                        "-audiodev pipewire,id=snd"
                        "-device intel-hda"
                        "-device hda-duplex,audiodev=snd"
                    ];
                };
                virtualisation.vmVariant.environment.sessionVariables.WLR_NO_HARDWARE_CURSORS = "1";
            }
        ];
    };
}
