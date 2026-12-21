# Boot splash: snowflake + TUI loader, and a TUI box for the LUKS passphrase.
# It runs before any user session exists, so it can't follow the runtime theme.
# It reads the carbonfox palette at build time instead.
{
    flake.modules.nixos.plymouth = { lib, pkgs, ... }:
    let
        palette = fromTOML (builtins.readFile ../../desktop/theme/palettes/carbonfox.toml);

        # "78a9ff" -> "0.470588, 0.662745, 1.000000", the format plymouth scripts take
        rgb = hex: lib.concatMapStringsSep ", " (
            i: toString (lib.fromHexString (builtins.substring i 2 hex) / 255.0)
        ) [ 0 2 4 ];

        # Fills in @slot@ in the script
        script = pkgs.replaceVars ./carbonfox.script {
            base = rgb palette.base;
            text = rgb palette.text;
            dim = rgb palette.overlay0;
            accent = rgb palette.accent;
            red = rgb palette.red;
        };

        theme = pkgs.runCommandLocal "plymouth-theme-carbonfox" {
            nativeBuildInputs = with pkgs; [ imagemagick librsvg ];
        } ''
            dir=$out/share/plymouth/themes/carbonfox
            mkdir -p $dir
            cp ${script} $dir/carbonfox.script

            # Snowflake, with its two blues swapped for the palette's
            sed -E \
                -e 's/#(699ad7|7eb1dd|7ebae4)/#${palette.blue}/g' \
                -e 's/#(415e9a|4a6baf|5277c3)/#${palette.accent}/g' \
                ${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg > logo.svg
            rsvg-convert -w 200 -h 200 logo.svg -o $dir/logo.png

            # Single pixels, tiled by the script to draw lines and blocks
            magick -size 1x1 xc:'#${palette.accent}' PNG32:$dir/accent.png
            magick -size 1x1 xc:'#${palette.surface1}' PNG32:$dir/track.png
            magick -size 1x1 xc:'#${palette.text}' PNG32:$dir/cursor.png

            cat > $dir/carbonfox.plymouth <<END
            [Plymouth Theme]
            Name=carbonfox
            Description=NixOS snowflake with a TUI loader and prompt
            ModuleName=script

            [script]
            ImageDir=$dir
            ScriptFile=$dir/carbonfox.script
            END
        '';
    in
    {
        boot.plymouth = {
            enable = true;
            theme = "carbonfox";
            themePackages = [ theme ];
            # The only font in the initrd, so every Image.Text uses it
            font = "${pkgs.jetbrains-mono}/share/fonts/truetype/JetBrainsMono-Regular.ttf";
        };

        # Keep kernel and systemd messages off the splash. Failures still show.
        boot.consoleLogLevel = 3;
        boot.kernelParams = [
            "quiet"
            "udev.log_level=3"
            "systemd.show_status=auto"
        ];
    };
}
