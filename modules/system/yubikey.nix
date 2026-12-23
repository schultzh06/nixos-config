{
    flake.modules.nixos.yubikey = { pkgs, ... }: {
        services.pcscd.enable = true;
        environment.systemPackages = with pkgs; [
            yubikey-manager
            restic
            sbctl
            (runCommand "fusermount-shim" { } ''
                mkdir -p $out/bin
                ln -s /run/wrappers/bin/fusermount3 $out/bin/fusermount
            '')
        ];
    };
}
