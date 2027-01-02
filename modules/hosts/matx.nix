{ inputs, config, ... }: {
    flake.modules.nixos.matx = {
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
        # Load the GPU driver in the initrd so the boot splash gets native resolution
        hardware.amdgpu.initrd.enable = true;
        hardware.graphics = {
            enable = true;
            enable32Bit = true;
        };
    };

    flake.nixosConfigurations.matx = inputs.nixpkgs.lib.nixosSystem {
        modules = with config.flake.modules.nixos; [
            desktop
            matx
            matx-disks
            ollama
            secure-boot
            {
                home-manager.users.schultzh.imports = [
                    config.flake.modules.homeManager.ollama
                ];
            }
        ];
    };
}
