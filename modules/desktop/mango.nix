{ inputs, ... }: {
    flake.modules.nixos.mango = { pkgs, config, ... }: {
        imports = [ inputs.mango.nixosModules.mango ];

        programs.mango.enable = true;

        environment.etc."mango/config.conf".source = "${config.programs.mango.package}/etc/mango/config.conf";

        environment.systemPackages = with pkgs; [
            kitty
            foot
        ];
    };
}
