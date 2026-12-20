{
    flake.modules.homeManager.zathura = {
        programs.zathura = {
            enable = true;
            options = {
                recolor = true;
                recolor-lightcolor = "#161616";
                recolor-darkcolor = "#f2f4f8";
                default-bg = "#0c0c0c";
                statusbar-bg = "#2a2a2a";
                adjust-open = "width";
                selection-clipboard = "clipboard";
            };
        };
    };
}
