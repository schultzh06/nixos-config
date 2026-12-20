{
    flake.modules.nixos.docker = {
        virtualisation.docker = {
            enable = true;
            enableOnBoot = false;
        };
        users.users.schultzh.extraGroups = [ "docker" ];
    };
}
