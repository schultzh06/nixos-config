{ inputs, config, ... }: {
    flake.nixosConfigurations.vm = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            config.flake.modules.nixos.base
            config.flake.modules.nixos.mango
            config.flake.modules.nixos.home-manager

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
                ];

                # Options here to make it play nice with graphics and actually draw correctly. Tested on arch-matx with full amd
                virtualisation.vmVariant.virtualisation = {
                    memorySize = 4096;
                    cores = 4;
                    qemu.options = [
                        "-vga none"
                        "-device virtio-vga-gl"
                        "-display gtk,gl=on,grab-on-hover=on"
                    ];
                };
                virtualisation.vmVariant.environment.sessionVariables.WLR_NO_HARDWARE_CURSORS = "1";
            }
        ];
    };
}
