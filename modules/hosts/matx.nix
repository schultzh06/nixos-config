{ inputs, config, ... }: {
    flake.nixosConfigurations.matx = inputs.nixpkgs.lib.nixosSystem {
        modules = [
            config.flake.modules.nixos.desktop

            {
                networking.hostName = "nix-matx";
                nixpkgs.hostPlatform = "x86_64-linux";
                system.stateVersion = "26.11";

                boot.initrd.availableKernelModules = [
                    "nvme"
                    "ahci"
                    "xhci_pci"
                    "usbhid"
                    "usb_storage"
                    "sd_mod"
                ];
                boot.kernelModules = [ "kvm-amd" ];

                hardware.enableRedistributableFirmware = true;
                hardware.cpu.amd.updateMicrocode = true;
                hardware.graphics = {
                    enable = true;
                    enable32Bit = true;
                };

                image.modules.iso = {
                    users.users.schultzh.initialPassword = "test";
                    isoImage = {
                        makeEfiBootable = true;
                        makeUsbBootable = true;
                        squashfsCompression = "zstd -Xcompression-level 6";
                    };
                };
            }
        ];
    };
}
