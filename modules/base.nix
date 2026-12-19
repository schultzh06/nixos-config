{
    flake.modules.nixos.base = { pkgs, ... }: {
        time.timeZone = "America/New_York";
        i18n.defaultLocale = "en_US.UTF-8";

        users.users.schultzh = {
            isNormalUser = true;
            extraGroups = [ "wheel" ];
            initialPassword = "test";
        };

        nix.settings.experimental-features = [ "nix-command" "flakes" ];

        nixpkgs.config.allowUnfree = true;

        environment.systemPackages = with pkgs; [
            git
            neovim
            curl
            fastfetch
        ];
    }; 
}
