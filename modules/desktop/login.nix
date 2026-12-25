{
    flake.modules.nixos.login = { config, pkgs, ... }: {

        console.font = "${pkgs.terminus_font}/share/consolefonts/ter-u20n.psf.gz";
        console.colors = [
            "161616"
            "ee5396"
            "25be6a"
            "08bdba"
            "78a9ff"
            "be95ff"
            "33b1ff"
            "dfdfe0"
            "484848"
            "f16da6"
            "46c880"
            "2dc7c4"
            "8cb6ff"
            "c8a5ff"
            "52bdff"
            "e4e4e5"
        ];

        environment.etc."issue".text = ''
                        ...       .....      ...
                       ::::.      ':::::    .::::
                       ':::::       :::::. :::::'
                        ':::::       ::::::::::'
                   ......::::::.......::::::::
                  .:::::::::::::::::::.':::::       :.
                 :::::::::::::::::::::: ':::::     ::::
                         .::::           ':::::  .:::::
                        :::::'            '::::'.:::::
                      .:::::                ::'.:::::
            .::::::::::::::                  ':::::::::::::.
            '::::::::::::'.                  ::::::::::::::'
                   :::::'.::                :::::'
                  :::::'.::::.            .:::::
                 :::::'  :::::.           '''''''
                 ::::     :::::. :::::::::::::::::::::'
                  ':       :::::.':::::::::::::::::::'
                          ::::::::''''''''''::::::'''''''''
                        .::::::::::       :::::.
                       .::::: ':::::       :::::.
                       ::::'    :::::.      '::::
                        ''''      '''''''       ''''
        '';

        services.greetd = {
            enable = true;
            settings = {
                initial_session = {
                    command = "mango";
                    user = "schultzh";
                };
                default_session.command = builtins.concatStringsSep " " [
                    "${pkgs.tuigreet}/bin/tuigreet"
                    "--time --remember --asterisks --issue --greet-align left --width 52"
                    "--theme 'border=blue;text=white;greet=cyan;prompt=blue;time=cyan;action=brightblack;button=blue;container=black;input=white'"
                    "--cmd mango"
                    "--sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
                ];
            };
        };
    };
}
