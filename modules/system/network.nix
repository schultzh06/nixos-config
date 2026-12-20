{
    flake.modules.nixos.network = {
        networking.networkmanager.enable = true;
        users.users.schultzh.extraGroups = [ "networkmanager" ];
    };
}
