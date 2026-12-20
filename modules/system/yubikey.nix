{
    flake.modules.nixos.yubikey = { pkgs, ... }: {
        services.pcscd.enable = true;
        environment.systemPackages = with pkgs; [
            yubikey-manager
            restic
            sbctl
        ];
    };
}
