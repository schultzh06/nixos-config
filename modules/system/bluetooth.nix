{
    flake.modules.nixos.bluetooth = {
        hardware.bluetooth.enable = true;
    };

    flake.modules.homeManager.bluetooth = { pkgs, ... }: {
        home.packages = with pkgs; [
            bluetui
        ];
    };
}
