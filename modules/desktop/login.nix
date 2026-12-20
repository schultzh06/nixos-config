{
    flake.modules.nixos.login = { pkgs, ... }: {
        services.greetd = {
            enable = true;
            settings = {
                initial_session = {
                    command = "mango";
                    user = "schultzh";
                };
                default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd mango";
            };
        };
    };
}
