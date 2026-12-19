{ inputs, config, ... }: {
    flake.nixosConfigurations.vm = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            config.flake.modules.nixos.base
            config.flake.modules.nixos.mango

            {
                networking.hostName = "vm";
                nixpkgs.hostPlatform = "x86_64-linux";
                system.stateVersion = "26.11";
                virtualisation.vmVariant.virtualisation = {
                    memorySize = 4096;
                    cores = 4;
                    qemu.options = [
                        "-vga none"
                        "-device virtio-vga-gl"
                        "-display gtk,gl=on"
                    ];
                };
                virtualisation.vmVariant.environment.sessionVariables.WLR_NO_HARDWARE_CURSORS = "1";
            }
        ];
    };
}
