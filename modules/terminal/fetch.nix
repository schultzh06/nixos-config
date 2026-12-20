{ inputs, ... }: {
    flake.modules.homeManager.fetch = {
        imports = [ inputs.fetch.homeManagerModules.default ];

        programs.fetch = {
            enable = true;
            labelColor = "cyan";
            spin = "y";
        };
    };
}
