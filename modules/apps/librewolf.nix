{
    flake.modules.homeManager.librewolf = { config, ... }: {
        xdg.configFile."librewolf/librewolf/librewolf.overrides.cfg".source =
            config.home.file.".librewolf/librewolf.overrides.cfg".source;

        programs.librewolf = {
            enable = true;
            settings = {
                "privacy.sanitize.sanitizeOnShutdown" = true;
                "privacy.resistFingerPrinting" = true;
                "privacy.clearOnShutdown_v2.browsingHistoryAndDownloads" = true;
                "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
                "sidebar.revamp" = true;
                "sidebar.verticalTabs" = true;
                "browser.tabs.allow_transparent_browser" = true;
            };
            policies.Cookies.Allow = [
                "https://accounts.google.com"
                "https://youtube.com"

                "https://login.microsoftonline.com"

                "https://github.com"
            ];
        };
    };
}
