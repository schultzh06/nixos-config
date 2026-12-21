{ inputs, config, ... }: {
    flake.nixosConfigurations.vm = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            config.flake.modules.nixos.desktop

            {
                networking.hostName = "vm";
                nixpkgs.hostPlatform = "x86_64-linux";
                system.stateVersion = "26.11";

                users.users.schultzh.initialPassword = "test";

                # Options here to make it play nice with graphics and actually draw correctly. Tested on arch-matx with full amd
                virtualisation.vmVariant.virtualisation = {
                    diskImage = null;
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
                    sharedDirectories.nixos = {
                        source = "/home/schultzh/nixos";
                        target = "/home/schultzh/nixos";
                    };
                };
                virtualisation.vmVariant.environment.sessionVariables.WLR_NO_HARDWARE_CURSORS = "1";
            }
        ];
    };
}
