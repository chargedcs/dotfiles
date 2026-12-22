{ ... }:
{
    imports = [ ../common/niri.nix ];
    programs.niri.settings = {
        outputs."DP-1" = {
            mode = {
                width = 1920;
                height = 1080;
                refresh = 143.981;
            };

            scale = 1.0;

            transform = {
                rotation = 0;
                flipped = false;
            };
        };

        binds = {
            "Mod+Shift+V".action.spawn-sh = "firefox -P School";
            "Mod+Shift+Escape" = {
                allow-inhibiting = false;
                action.spawn = [ "/home/sou/.local/bin/niri-computer-use" "stop" ];
            };
        };

        layout = {
            background-color = "#1e1e2e";
            focus-ring.active.color = "#c4a7e7";
            focus-ring.inactive.color = "#505050";
            border = {
                enable = false;
                width = 4;
                active = { color = "#ffc87f"; };
                inactive = { color = "#505050"; };
            }; 

        };
    };
}
