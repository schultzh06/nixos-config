{ config, ... }:
let
    inherit (config.flake.modules) nixos homeManager;
in
{
    flake.modules.nixos.desktop = {
        # System modules
        imports = with nixos; [
            base
            mango
            # labwc
            # plasma
            home-manager
            zsh
            lock
            audio
            login
            plymouth
            gtk
            network
            power
            bluetooth
            docker
            tailscale
            printing
            dev
            yubikey
            gaming
        ];

        # User modules
        home-manager.users.schultzh.imports = with homeManager; [
            mango
            # labwc
            # plasma
            quickshell
            waybar
            fuzzel
            # mako # quickshell does notifications now
            fonts
            kitty
            terminal
            zsh
            lock
            audio
            yazi
            wallpaper
            theme
            polkit
            gtk
            zathura
            btop
            cava
            fastfetch
            bluetooth
            spotify
            brave
            dev
            fetch
            gaming
            productivity
            librewolf
        ];
    };
}
