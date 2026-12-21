{
    flake.modules.nixos.matx-disks = {
        boot.loader.systemd-boot = {
            enable = true;
            configurationLimit = 5;
        };
        boot.loader.timeout = 0;
        boot.loader.efi.canTouchEfiVariables = false;

        boot.initrd.luks.devices.nixos = {
            device = "/dev/disk/by-partlabel/nixos";
            allowDiscards = true;
        };

        fileSystems = {
            "/" = {
                device = "/dev/mapper/nixos";
                fsType = "btrfs";
                options = [
                    "subvol=@"
                    "compress=zstd"
                    "noatime"
                ];
            };
            "/home" = {
                device = "/dev/mapper/nixos";
                fsType = "btrfs";
                options = [
                    "subvol=@home"
                    "compress=zstd"
                    "noatime"
                ];
            };
            "/nix" = {
                device = "/dev/mapper/nixos";
                fsType = "btrfs";
                options = [
                    "subvol=@nix"
                    "compress=zstd"
                    "noatime"
                ];
            };
            "/boot" = {
                device = "/dev/disk/by-label/EFI";
                fsType = "vfat";
                options = [ "umask=0077" ];
            };
        };

        zramSwap.enable = true;
    };
}
