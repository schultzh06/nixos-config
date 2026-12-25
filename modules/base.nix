{
    flake.modules.nixos.base = { pkgs, ... }: {
        time.timeZone = "America/New_York";
        i18n.defaultLocale = "en_US.UTF-8";

        users.users.schultzh = {
            isNormalUser = true;
            extraGroups = [ "wheel" ];
        };

        nix.settings.experimental-features = [
            "nix-command"
            "flakes"
        ];
        nix.gc = {
            automatic = true;
            dates = "weekly";
            options = "--delete-older-than 14d";
        };
        nix.optimise.automatic = true;

        nixpkgs.config.allowUnfree = true;

        # mount USB drives without sudo: udisksctl mount -b /dev/sdX1
        services.udisks2.enable = true;

        environment.systemPackages = with pkgs; [
            git
            neovim
            curl
            fastfetch
        ];
    };
}
