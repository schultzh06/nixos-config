{ inputs, config, ... }: {
    flake.nixosConfigurations.matx-iso = inputs.nixpkgs.lib.nixosSystem {
        modules = with config.flake.modules.nixos; [
            desktop
            matx
            {
                image.modules.iso = { pkgs, ... }: {
                    environment.systemPackages = with pkgs; [
                        cryptsetup
                        btrfs-progs
                        gptfdisk
                    ];
                    boot.supportedFilesystems.btrfs = true;

                    users.users.schultzh.initialPassword = "changeme";
                    environment.etc."nixos-config".source = inputs.self;
                    environment.etc."nixos-system".source =
                        config.flake.nixosConfigurations.matx.config.system.build.toplevel;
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
