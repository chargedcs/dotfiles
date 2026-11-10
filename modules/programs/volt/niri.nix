{ ... }:
{
    imports = [ ../common/niri.nix ];
    programs.niri.settings = {
        spawn-at-startup = [
            { command = [ "waybar" ]; } # top bar
            { command = [ "nm-applet" ]; } # networkmanager
            { command = [ "fcitx5" ]; } # keyboards
            { command = [ "swaybg" "-i" "${../../../assets/wallpapers/volt.jpg}" ]; } # wallpaper
        ];

        outputs."eDP-1" = {
            mode = {
                width = 1920;
                height = 1080;
                refresh = 60.012;
            };

            scale = 1.25;

            transform = {
                rotation = 0;
                flipped = false;
            };
        };

        layout = {
            focus-ring.active.color = "#d84e4a";
            focus-ring.inactive.color = "#1d1d1d";
        };
        binds."Mod+Shift+V".action.spawn-sh = "firefox -P school";
    };
}
